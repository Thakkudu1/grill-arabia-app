import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import { getAuth, signInWithEmailAndPassword, signOut, onAuthStateChanged } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import { getDatabase, ref, push, set, serverTimestamp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";
import { firebaseConfig } from "../firebase-config.js";
const app=initializeApp(firebaseConfig),auth=getAuth(app),db=getDatabase(app);
const menuItems=[{category:"Grill & Alfaham",items:[["Alfaham Full",700],["Alfaham Half",350],["Alfaham Quarter",200]]},{category:"Breads & Sides",items:[["Porotta",25],["Gobi Manchurian",160]]},{category:"Drinks",items:[["Goli Soda",50],["Water",95]]},{category:"Rice",items:[["Chicken Rice",210]]},{category:"Curries",items:[["Chicken Curry",230]]}];
let station="",cart={};
const $=id=>document.getElementById(id), total=()=>Object.entries(cart).reduce((s,[n,q])=>s+q*priceOf(n),0);
const priceOf=n=>menuItems.flatMap(c=>c.items).find(x=>x[0]===n)?.[1]||0;
function renderStations(){ $("stations").innerHTML=[...Array(7)].map((_,i)=>'T'+(i+1)).concat([...Array(7)].map((_,i)=>'P'+(i+1))).map(s=>'<button class="station '+(station===s?'active':'')+'" data-s="'+s+'">'+s+'</button>').join('');document.querySelectorAll("[data-s]").forEach(b=>b.onclick=()=>{station=b.dataset.s;cart={};$("stationTitle").textContent=station+" • New order";renderStations();renderMenu()})}
function renderMenu(){$("menu").innerHTML=menuItems.map(c=>'<h3 class="category">'+c.category+'</h3>'+c.items.map(([n,p])=>'<div class="item"><div>'+n+'<br><small>₹'+p+'</small></div><div class="qty"><button data-minus="'+n+'">−</button><b>'+(cart[n]||0)+'</b><button data-plus="'+n+'">+</button></div></div>').join('')).join('');document.querySelectorAll("[data-plus]").forEach(b=>b.onclick=()=>{cart[b.dataset.plus]=(cart[b.dataset.plus]||0)+1;renderMenu()});document.querySelectorAll("[data-minus]").forEach(b=>b.onclick=()=>{let n=b.dataset.minus;cart[n]=Math.max(0,(cart[n]||0)-1);if(!cart[n])delete cart[n];renderMenu()});$("total").textContent=total();$("sendOrder").disabled=!station||!total()}
$("signIn").onclick=async()=>{try{await signInWithEmailAndPassword(auth,$("email").value,$("password").value);$("loginMsg").textContent="Signed in"}catch(e){$("loginMsg").textContent=e.message}};
$("logout").onclick=()=>signOut(auth);
onAuthStateChanged(auth,u=>{$("login").hidden=!!u;$("app").hidden=!u;if(u){$("who").textContent=u.email;renderStations();renderMenu()}});
$("sendOrder").onclick=async()=>{if(!station||!total())return;const order={station,items:Object.entries(cart).map(([name,qty])=>({name,qty,price:priceOf(name)})),total:total(),status:"New",createdAt:serverTimestamp(),createdBy:auth.currentUser.email};try{await push(ref(db,"orders"),order);$("msg").textContent="Order sent to owner dashboard ✓";cart={};renderMenu()}catch(e){$("msg").textContent="Could not sync: "+e.message}};

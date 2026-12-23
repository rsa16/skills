// ----------------- Page Loaded After User Sign-in -------------------------//
// ----------------- Firebase Setup & Initialization ------------------------//

import { initializeApp } from "https://www.gstatic.com/firebasejs/13.5.1/firebase-app.js";
import { getAuth, signOut } from "https://www.gstatic.com/firebasejs/13.5.1/firebase-auth.js"
import { getDatabase, ref, set, update, get, child, remove } from "https://www.gstatic.com/firebasejs/13.5.1/firebase-database.js"

const firebaseConfig = {
  apiKey: "[redacted]",
  authDomain: "[redacted]",
  databaseURL: "[redacted]",
  projectId: "[redacted]",
  storageBucket: "[redacted]",
  messagingSenderId: "[redacted]",
  appId: "[redacted]"
};

// Initialize Firebase and Firebase Auth
const app = initializeApp(firebaseConfig);
const auth = getAuth();
const db = getDatabase();

// ---------------------// Get reference values -----------------------------
let userLink = document.getElementById("userLink");
let signOutLink = document.getElementById("signOut");
let welcome = document.getElementById("welcome");
let currentUser = null; 


// ----------------------- Get User's Name'Name ------------------------------
function getUsername() {
  const keepLoggedIn = JSON.parse(localStorage.getItem("keepLoggedIn"));
  const storage = keepLoggedIn ? localStorage : sessionStorage;
  currentUser = JSON.parse(storage.getItem("user"))
}

// Sign-out function that will remove user info from local/session storage and
// sign-out from FRD
async function signOutUser() {
  sessionStorage.removeItem("user");
  localStorage.removeItem("user");
  localStorage.removeItem("keepLoggedIn");

  try {
    await signOut(auth);
    window.location = "signIn.html"
  } catch (e) {
    console.error("Sign out error")
  }
}


// ------------------------Set (insert) data into FRD ------------------------
async function setData(userId, year, month, day, temperature) {
  try {
    await set(ref(db, `users/${userId}/data/${year}/${month}`), {
      [day]: temperature
    });

    alert("Data stored successfully!");
  } catch (e) {
    alert("There was an error: " + e)
  }
}


// -------------------------Update data in database --------------------------
async function updateData(userId, year, month, day, temperature) {
  try {
    await update(ref(db, `users/${userId}/data/${year}/${month}`), {
      [day]: temperature
    });

    alert("Data stored successfully!");
  } catch (e) {
    alert("There was an error: " + e)
  }
}

// ----------------------Get a datum from FRD (single data point)---------------
async function getData(userID, year, month, day) {
  let yearVal = document.getElementById('yearVal');
  let monthVal = document.getElementById('monthVal');
  let dayVal = document.getElementById('dayVal');
  let tempVal = document.getElementById('tempVal');

  const dbref = ref(db);

  get(child(dbref, `users/${userID}/data/${year}/${month}`))
}


// ---------------------------Get a month's data set --------------------------
// Must be an async function because you need to get all the data from FRD
// before you can process it for a table or graph


// Add a item to the table of data



// -------------------------Delete a day's data from FRD ---------------------

// ------------------------- Reset Dropdowns and Inputs  ---------------------
function resetDropdownsAndInputs() {
  document.getElementById('year').selectedIndex = 0;
  document.getElementById('month').selectedIndex = 0;
  document.getElementById('day').selectedIndex = 0;
  document.getElementById('temperature').value = "";
}

// --------------------------- Home Page Loading -----------------------------
function configureLink(link, text, href, linkClass, colorClass) {
  link.textContent = text;
  link.href = href;
  link.classList.remove("nav-link", "btn", "btn-primary", "btn-success");
  link.classList.add(linkClass, colorClass);
}

window.onload = function() {
  // ------------------------- Set Welcome Message -------------------------
  getUsername();

  if (currentUser === null) {
    configureLink(userLink, "Create New Account", "register.html", "btn", "btn-primary");
    configureLink(signOutLink, "Sign In", "signIn.html", "btn", "btn-success");
    signOutLink.onclick = null;
  } else {
    welcome.textContent = "Welcome, " + currentUser.firstName;
    configureLink(userLink, currentUser.firstName, "#", "btn", "btn-primary");
    configureLink(signOutLink, "Sign Out", "", "nav-link", "btn-success");
    signOutLink.onclick = signOutUser;
  }
}
  
  // Get, Set, Update, Delete Sharkriver Temp. Data in FRD
  // Set (Insert) data function call
  document.getElementById('set').onclick = function() {
    const year = document.getElementById('year').value;
    const month = document.getElementById('month').value;
    const day = document.getElementById('day').value;
    const temperature = document.getElementById('temperature').value;
    const userID = currentUser.uid;

    setData(userID, year, month, day, temperature);
    resetDropdownsAndInputs();
  };

  // Update data function call
  document.getElementById('update').onclick = function() {
    const year = document.getElementById('year').value;
    const month = document.getElementById('month').value;
    const day = document.getElementById('day').value;
    const temperature = document.getElementById('temperature').value;
    const userID = currentUser.uid;

    updateData(userID, year, month, day, temperature);
    resetDropdownsAndInputs();
  };

  // Get a datum function call
  document.getElementById('get').onclick = function() {
    const year = document.getElementById('getYear').value;
    const month = document.getElementById('getMonth').value;
    const day = document.getElementById('getDay').value;

    document.getElementById('year').selectedIndex = 0;
    document.getElementById('month').selectedIndex = 0;
    document.getElementById('day').selectedIndex = 0;
  }

  // Get a data set function call
  

  // Delete a single day's data function call
  


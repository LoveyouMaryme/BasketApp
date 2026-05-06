"use strict";
// Elements
const itemLink = document.getElementById("item-link");
// Buttons
const addItemBtn = document.getElementById("add-item-btn");
// Events
itemLink.onclick = () => {
    console.log("Link : ", itemLink.value);
};
addItemBtn.onclick = () => {
    console.log("You clicked on the fetch button");
};
//# sourceMappingURL=popup.js.map
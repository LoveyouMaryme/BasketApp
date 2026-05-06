// Elements
const itemLink = <HTMLInputElement>document.getElementById("item-link");

// Buttons
const addItemBtn = <HTMLButtonElement>document.getElementById("add-item-btn");

// Events
itemLink!.onclick = () => {
  console.log("Link : ", itemLink.value);
};

addItemBtn!.onclick = () => {
  console.log("You clicked on the fetch button");
};

// Creating new cards for each new item

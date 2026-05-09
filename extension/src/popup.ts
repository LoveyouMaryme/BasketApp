// Elements
const itemLink = <HTMLInputElement>document.getElementById("item-link");

// Buttons
const addItemBtn = <HTMLButtonElement>document.getElementById("add-item-btn");

// Events
itemLink!.onclick = () => {
  console.log("Link : ", itemLink.value);
};

addItemBtn!.onclick = async () => {
  const [tab] = await chrome.tabs.query({
    active: true,
    currentWindow: true,
  });
  console.log("You clicked on the fetch button");
  console.log(tab);

  if (tab.id) {
    chrome.tabs.sendMessage(tab.id, {
      event: "GET_PRODUCT_INFO",
    });
  }
};

// Creating new cards for each new item

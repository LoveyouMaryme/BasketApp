chrome.sidePanel
  .setPanelBehavior({ openPanelOnActionClick: true })
  .catch((error) => console.error(error));

// object we send from the popup to the js
chrome.runtime.onMessage.addListener((data) => {
  switch (data.event) {
    case "fetchURL":
      console.log("Looking for Data");
  }
});

chrome.sidePanel
  .setPanelBehavior({ openPanelOnActionClick: true })
  .catch((error) => console.error(error));

chrome.runtime.onMessage.addListener((data) => {});

// chrome.scripting.executeScript({
//   target: {tabId: tab.id},
//   files: ["dis"]
// })

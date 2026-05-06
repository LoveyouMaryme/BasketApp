const productData = {
  title: document.title,
  url: window.location.href,
};

chrome.runtime.sendMessage({
  type: "PRODUCT_DATA",
  payload: productData,
});

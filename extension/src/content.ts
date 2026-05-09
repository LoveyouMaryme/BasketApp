import { JsonLdExtractor } from "./extractors/JsonLdExtractor";

console.log("content script loaded");

const productData = {
  title: document.title,
  url: window.location.href,
};

chrome.runtime.onMessage.addListener((data) => {
  switch (data.event) {
    case "GET_PRODUCT_INFO":
      console.log("Getting Info");
      const extractor = new JsonLdExtractor(document);
      const productData = extractor.extract();
  }
});

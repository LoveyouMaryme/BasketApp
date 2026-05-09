import { ProductData } from "../types/ProductData";
import { Extractor } from "./Extractor";

/**
 * Extracts product information from JSON-LD script tags.
 */
export class JsonLdExtractor extends Extractor {
  private document: Document;

  constructor(document: Document) {
    super();
    this.document = document;
  }

  /**
   * Finds a single Product object in the page's JSON-LD data.
   *
   * @param document The page document to search
   * @returns The product data if found, otherwise null.
   */

  extract(): ProductData | null {
    const script = document.querySelectorAll(
      'script[type="application/ld+json"]',
    );

    console.log(script);
    const itemInfo = JSON.parse(script[0].textContent[0]);
    console.log(itemInfo);

    return null;
  }
}

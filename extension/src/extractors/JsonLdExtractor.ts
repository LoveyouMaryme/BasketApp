import { ProductData } from "../types/ProductData";
import { Extractor } from "./Extractor";
import { JsonLdObject, JsonLdData } from "../types/JsonLfdData";

/**
 * Extracts product information from JSON-LD script tags.
 */
export class JsonLdExtractor extends Extractor {
  private scripts: NodeListOf<Element>;
  private correctTypes: string[] = ["Product"];

  constructor(document: Document) {
    super();
    this.scripts = document.querySelectorAll(
      'script[type="application/ld+json"]',
    );
  }

  /**
   *
   */
  extractItem(): ProductData | null {
    const candidates = this.getCandidates();
    const candidate = candidates[0];
    let url = "";
    let price = 0;

    const offer = this.extractOffer(candidate);
    debugger;

    const title = candidate["title"];
    if (typeof title !== "string") return null;

    if (offer !== null) {
      let url = offer["url"];
      let price = offer["price"];

      if (typeof url !== "string") return null;
      if (typeof price !== "number") return null;
    }

    const item: ProductData = {
      title,
      url,
      price,
    };

    return item;
  }

  extractOffer(candidate: JsonLdObject | null) {
    if (!candidate) {
      return null;
    }

    if (!this.checkType([candidate])) {
      return null;
    }

    const offers = candidate["offers"];

    if (
      typeof offers !== "object" ||
      offers === null ||
      Array.isArray(offers)
    ) {
      return null;
    }
    const offer = offers as Record<string, unknown>;

    return offer;
  }

  /**
   * Check the type of the JSON-LD data
   * @returns True if JSON-LD is equal to "Product", False if not
   */

  checkType(json: JsonLdObject[]): boolean {
    if (json.length === 0) {
      return false;
    }

    const type = json[0]["@type"];

    return typeof type === "string" && this.correctTypes.includes(type);
  }

  /**
   * Breaks down the JSON-LD so we can locate where the "@type" field is.
   *
   * @returns The list of product information candidates or null if JSON-LD doesn't exist
   */
  getCandidates(): JsonLdObject[] {
    const itemInfo = this.extractJson();

    if (itemInfo === null) {
      return [];
    }

    if (Array.isArray(itemInfo)) {
      return itemInfo;
    }

    if ("@graph" in itemInfo && Array.isArray(itemInfo["@graph"])) {
      return itemInfo["@graph"] as JsonLdObject[];
    }

    return [itemInfo];
  }

  /**
   * Extract the page's JSON-LD data and turn it into a json
   *
   * @param document The page document to search
   * @returns The product data if found, otherwise null.
   */

  extractJson(): JsonLdData | null {
    try {
      return JSON.parse(this.scripts[0].textContent || "") as JsonLdData;
    } catch {
      return null;
    }
  }
}

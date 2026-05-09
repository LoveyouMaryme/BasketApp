import { ProductData } from "../types/ProductData";

export abstract class Extractor {
  abstract extract(document: Document): ProductData | null;
}

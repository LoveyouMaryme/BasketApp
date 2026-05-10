import { ProductData } from "../types/ProductData";

export abstract class Extractor {
  abstract extractItem(): ProductData | null;
}

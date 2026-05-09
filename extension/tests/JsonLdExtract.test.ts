import { describe, expect, it } from "vitest";
import { JsonLdExtractor } from "../src/extractors/JsonLdExtractor";

describe("JsonLdExtractor", () => {
  it("can read a JSON-LD script form the document", () => {
    document.body.innerHTML = `
        <script type="application/ld+json">
        [
        {
            "@context": "https://schema.org/",
            "@type": "Product",
            "name": "TEXTURED STRAIGHT LEG PANTS",
            "brand": "ZARA",
            "sku": "532297736-306-2",
            "mpn": "532297736-306-2",
            "description": "Mid-rise pants with an elastic waistband. Textured fabric detail. Straight leg.",
            "image": "https://static.zara.net/assets/public/2f89/f9be/e9694dd3b5cc/7810505d1608/01165135306-p/01165135306-p.jpg?ts=1777378155883&w=1920",
            "color": "Light yellow",
            "size": "S",
            "material": "polyester/viscose/hemp",
            "additionalProperty": [
            {
                "@type": "PropertyValue",
                "propertyID": "Composition",
                "name": "OUTER SHELL",
                "value": "52% polyester, 30% viscose, 8% hemp, 7% cotton, 3% elastane"
            }
            ],
            "offers": {
            "@type": "Offer",
            "priceCurrency": "CAD",
            "price": "45.9",
            "url": "https://www.zara.com/ca/en/textured-straight-leg-pants-p01165134.html",
            "itemCondition": "https://schema.org/NewCondition",
            "availability": "https://schema.org/InStock"
            }
        }
        ]
        </script>
        `;

    const extractor = new JsonLdExtractor(document);

    const result = extractor.extractJson();

    // expect(result?.price).toBe(45.9);
    // expect(result?.currency).toBe("CAD");
    // expect(result?.title).toBe("TEXTURED STRAIGHT LEG PANTS");

    expect(result).toBe(`{
            "@context": "https://schema.org/",
            "@type": "Product",
            "name": "TEXTURED STRAIGHT LEG PANTS",
            "brand": "ZARA",
            "sku": "532297736-306-2",
            "mpn": "532297736-306-2",
            "description": "Mid-rise pants with an elastic waistband. Textured fabric detail. Straight leg.",
            "image": "https://static.zara.net/assets/public/2f89/f9be/e9694dd3b5cc/7810505d1608/01165135306-p/01165135306-p.jpg?ts=1777378155883&w=1920",
            "color": "Light yellow",
            "size": "S",
            "material": "polyester/viscose/hemp",
            "additionalProperty": [
            {
                "@type": "PropertyValue",
                "propertyID": "Composition",
                "name": "OUTER SHELL",
                "value": "52% polyester, 30% viscose, 8% hemp, 7% cotton, 3% elastane"
            }
            ],
            "offers": {
            "@type": "Offer",
            "priceCurrency": "CAD",
            "price": "45.9",
            "url": "https://www.zara.com/ca/en/textured-straight-leg-pants-p01165134.html",
            "itemCondition": "https://schema.org/NewCondition",
            "availability": "https://schema.org/InStock"
            }
        }
      `);
  });
});

describe("checkType", () => {
  it("checks if the JSON-LD data is an appropriate type ('Product')", () => {
    document.body.innerHTML = `
      <script type="application/ld+json">
        {
          "@type": "Product",
          "name": "Test Shirt",
          "offers": {
            "price": "35.90",
            "priceCurrency": "CAD"
          }
        }
      </script>`;

    const extractor = new JsonLdExtractor(document);
    const result = extractor.checkType();

    expect(result).toBe(true);
  });

  it("returns false for Organization", () => {
    document.body.innerHTML = `
      <script type="application/ld+json">
      {
        "@context": "https://schema.org",
        "@type": "Organization",
        "name": "Example Organization",
        "url": "https://example.org",
        "logo": "https://example.org/logo.png",
        "sameAs": [
        "https://www.facebook.com/example",
        "https://twitter.com/example"
        ],
        "contactPoint": {
        "@type": "ContactPoint",
        "telephone": "+1-800-555-0100",
        "contactType": "Customer Service"
        }
      }
      </script>
      `;

    const extractor = new JsonLdExtractor(document);
    const result = extractor.checkType();

    expect(result).toBe(false);
  });

  it("detects product type in @graph", () => {
    document.body.innerHTML = `
      <script type="application/ld+json">
      {
      "@context": "https://schema.org",
      "@graph": [
        {
        "@type": "Product",
        "name": "Example Organization",
        "url": "https://example.org"
        },
        {
        "@type": "Product",
        "name": "Graph Product",
        "offers": {
          "@type": "Offer",
          "price": "29.99",
          "priceCurrency": "CAD"
        }
        }
      ]
      }
      </script>
      `;

    const extractor = new JsonLdExtractor(document);
    const result = extractor.checkType();

    expect(result).toBe(true);
  });

  it("returns false whyhen there's no JSON-LD", () => {
    document.body.innerHTML = `
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <title>Test</title>
      </head>
      <body>
        <p>Basic HTML content</p>
      </body>
    </html>
      `;

    const extractor = new JsonLdExtractor(document);
    const result = extractor.checkType();

    expect(result).toBe(false);
  });

  describe("getCandidates", () => {
    it("returns the array when JSON-LD is already an array", () => {
      document.body.innerHTML = `
      <script type="application/ld+json">
        [
          { "@type": "Product", "name": "Shirt" },
          { "@type": "Product", "name": "Pants" }
        ]
      </script>
    `;

      const extractor = new JsonLdExtractor(document);
      const candidates = extractor.getCandidates();

      expect(candidates).toHaveLength(2);
      expect(candidates[0]["name"]).toBe("Shirt");
    });

    it("returns @graph when JSON-LD contains a graph", () => {
      document.body.innerHTML = `
      <script type="application/ld+json">
        {
          "@context": "https://schema.org",
          "@graph": [
            { "@type": "Organization", "name": "Store" },
            { "@type": "Product", "name": "Shoes" }
          ]
        }
      </script>
    `;

      const extractor = new JsonLdExtractor(document);
      const candidates = extractor.getCandidates();

      expect(candidates).toHaveLength(2);
      expect(candidates[1]["@type"]).toBe("Product");
      expect(candidates[1]["name"]).toBe("Shoes");
    });

    it("wraps a single JSON-LD object in an array", () => {
      document.body.innerHTML = `
      <script type="application/ld+json">
        {
          "@type": "Product",
          "name": "Hat"
        }
      </script>
    `;

      const extractor = new JsonLdExtractor(document);
      const candidates = extractor.getCandidates();

      expect(candidates).toHaveLength(1);
      expect(candidates[0]["name"]).toBe("Hat");
    });
  });
});

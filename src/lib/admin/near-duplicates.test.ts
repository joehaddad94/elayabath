import { describe, expect, it } from "vitest";
import { nearDuplicates } from "./near-duplicates";

const c = (name: string, series = "", categoryName = "Bathtubs") => ({ id: name + categoryName, name, series, categoryName });
const names = (pairs: ReturnType<typeof nearDuplicates>) => pairs.map(([a, b]) => `${a.name}/${b.name}`);

describe("nearDuplicates", () => {
  it("flags a name that starts another, ignoring case and spacing", () => {
    expect(names(nearDuplicates([c("ALCOVE"), c("ALCO"), c("RECTO S"), c("Recto"), c("BELLA")]))).toEqual([
      "ALCO/ALCOVE",
      "Recto/RECTO S",
    ]);
  });

  it("leaves same names alone: they already link up", () => {
    expect(nearDuplicates([c("FLUX", "", "Tapware"), c("Flux", "", "Showers")])).toEqual([]);
  });

  it("leaves a pair alone once staff set a series on either", () => {
    expect(nearDuplicates([c("ALCO", "ALCO"), c("ALCOVE")])).toEqual([]);
  });

  it("ignores names too short to mean anything", () => {
    expect(nearDuplicates([c("AX"), c("AXE C")])).toEqual([]);
  });
});

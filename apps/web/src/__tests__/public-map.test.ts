import { describe, expect, it } from "vitest";
import {
  buildYandexStaticMapUrl,
  publicFooterMapBranches,
  publicMapBranches,
  resolveBranchMapMarkers,
} from "../shared/utils/public-map";

describe("public map helpers", () => {
  it("resolves separate markers and map links for the configured synthetic branches", () => {
    const markers = resolveBranchMapMarkers([
      { name: "Учебная", address: "Учебный центр, ул. Учебная, 3", lat: 52.596328, lng: 39.4900857 },
      { name: "Примерная", address: "Учебный центр, ул. Примерная, 1", lat: 52.6064322, lng: 39.5048586 },
      { name: "Без адреса", address: "" },
    ]);

    expect(markers).toHaveLength(2);
    expect(markers[0]).toMatchObject({
      address: "Учебный центр, ул. Учебная, 3",
      lat: 52.596328,
      lng: 39.4900857,
    });
    expect(markers[1]).toMatchObject({
      address: "Учебный центр, ул. Примерная, 1",
      lat: 52.6064322,
      lng: 39.5048586,
    });
    expect(new URL(markers[0].openUrl).searchParams.get("text")).toBe("Учебный центр, ул. Учебная, 3");
    expect(new URL(markers[1].openUrl).searchParams.get("text")).toBe("Учебный центр, ул. Примерная, 1");
  });

  it("builds a static map background without duplicate non-clickable point overlays", () => {
    const markers = resolveBranchMapMarkers([
      { name: "Учебная", address: "Учебный центр, ул. Учебная, 3", lat: 52.596328, lng: 39.4900857 },
      { name: "Примерная", address: "Учебный центр, ул. Примерная, 1", lat: 52.6064322, lng: 39.5048586 },
    ]);

    const url = buildYandexStaticMapUrl(markers, { width: 650, height: 300 });
    const params = new URL(url).searchParams;

    expect(url).toContain("https://static-maps.yandex.ru/1.x/");
    expect(params.get("pt")).toBeNull();
    expect(markers.map((marker) => marker.openUrl)).toHaveLength(2);
  });

  it("uses coordinates from branch map links for newly added branches", () => {
    const markers = resolveBranchMapMarkers([
      {
        name: "Новый филиал",
        address: "Учебный центр, новый адрес",
        map_url: "https://yandex.ru/maps/?ll=39.600000%2C52.610000&z=16",
      },
    ]);

    expect(markers).toHaveLength(1);
    expect(markers[0]).toMatchObject({
      address: "Учебный центр, новый адрес",
      lat: 52.61,
      lng: 39.6,
    });
  });

  it("uses the same visible active branches as public address text", () => {
    const branches = publicMapBranches([
      { name: "Старый формат", address: "Учебный центр, ул. Учебная, 3", is_active: true, show_on_site: null },
      { name: "Скрытый", address: "Учебный центр, скрытый адрес", is_active: true, show_on_site: false },
      { name: "Архивный", address: "Учебный центр, архивный адрес", is_active: false, show_on_site: true },
    ]);

    expect(branches.map((branch) => branch.address)).toEqual(["Учебный центр, ул. Учебная, 3"]);
  });

  it("falls back to the organization address when footer branches are unavailable", () => {
    const branches = publicFooterMapBranches(
      [{ name: "Скрытый", address: "Учебный центр, скрытый адрес", is_active: true, show_on_site: false }],
      "000000, Учебный центр, ул. Демонстрационная, 5а",
      "EdCRM"
    );

    expect(branches).toEqual([{ name: "EdCRM", address: "000000, Учебный центр, ул. Демонстрационная, 5а" }]);
  });
});

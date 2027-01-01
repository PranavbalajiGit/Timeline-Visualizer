import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { App } from "./App";

function mockHealthResponse(status: number, body: unknown) {
  return vi.spyOn(globalThis, "fetch").mockResolvedValue(
    new Response(JSON.stringify(body), {
      status,
      headers: { "Content-Type": "application/json" },
    }),
  );
}

describe("App", () => {
  it("shows connected state when the backend health check succeeds", async () => {
    const fetchMock = mockHealthResponse(200, { status: "ok" });

    render(<App />);

    expect(await screen.findByText("Connected")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/health");
  });

  it("shows unavailable state when the backend returns an error", async () => {
    mockHealthResponse(503, { status: "error" });

    render(<App />);

    expect(await screen.findByText("Unavailable")).toBeInTheDocument();
  });

  it("shows unavailable state when the network request fails", async () => {
    vi.spyOn(globalThis, "fetch").mockRejectedValue(new Error("network down"));

    render(<App />);

    expect(await screen.findByText("Unavailable")).toBeInTheDocument();
  });
});

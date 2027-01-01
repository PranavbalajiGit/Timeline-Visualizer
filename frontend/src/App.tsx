import { useEffect, useState } from "react";

type HealthStatus = "loading" | "ok" | "error";

export function App() {
  const [health, setHealth] = useState<HealthStatus>("loading");

  useEffect(() => {
    let cancelled = false;

    async function checkHealth() {
      try {
        const response = await fetch("/api/health");
        if (!response.ok) {
          throw new Error(`Health check failed: ${response.status}`);
        }
        const data = (await response.json()) as { status?: string };
        if (!cancelled) {
          setHealth(data.status === "ok" ? "ok" : "error");
        }
      } catch {
        if (!cancelled) {
          setHealth("error");
        }
      }
    }

    void checkHealth();
    return () => {
      cancelled = true;
    };
  }, []);

  return (
    <main className="app">
      <header className="hero">
        <p className="eyebrow">ChronoRoute</p>
        <h1>Turn Timeline exports into animated travel videos.</h1>
        <p className="lede">
          Privacy-first and free-first. Your Timeline data stays under your control. This is the
          Phase 0 foundation build.
        </p>
      </header>

      <section className="card" aria-labelledby="status-heading">
        <h2 id="status-heading">System status</h2>
        <p>
          Backend health:{" "}
          <span className={`status status-${health}`} data-testid="health-status">
            {health === "loading" ? "Checking..." : health === "ok" ? "Connected" : "Unavailable"}
          </span>
        </p>
        <p className="hint">
          Start the backend on <code>http://localhost:8000</code> to see a live connection.
        </p>
      </section>
    </main>
  );
}

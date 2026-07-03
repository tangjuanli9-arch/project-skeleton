export default function HomePage() {
  return (
    <main style={{ fontFamily: "system-ui, sans-serif", padding: "2rem" }}>
      <h1>{"{{PROJECT_NAME}}"}</h1>
      <p>{"{{PROJECT_MISSION}}"}</p>
      <p style={{ color: "#666", marginTop: "1rem" }}>
        Skeleton is set up. Edit <code>app/page.tsx</code> to begin.
      </p>
    </main>
  );
}

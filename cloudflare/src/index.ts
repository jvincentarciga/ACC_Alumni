import type { Env } from "./types";
import { renderPublicPage } from "./pages";

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);

    if (url.pathname === "/health") {
      const result = await env.DB.prepare("SELECT 1 AS ok").first<{ ok: number }>();
      if (result?.ok !== 1) {
        return Response.json({ error: "Database health check failed" }, { status: 503 });
      }

      return Response.json({ status: "ok" }, {
        headers: { "Cache-Control": "no-store" },
      });
    }

    if (url.pathname.startsWith("/assets/")) {
      url.pathname = url.pathname.slice("/assets".length);
      return env.ASSETS.fetch(new Request(url, request));
    }

    const page = await renderPublicPage(request, env);
    if (page) {
      return page;
    }

    return Response.json(
      { error: "The Cloudflare migration is not complete yet." },
      { status: 503, headers: { "Cache-Control": "no-store" } },
    );
  },
} satisfies ExportedHandler<Env>;

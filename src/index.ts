export interface Env {
  DB: D1Database;
}

type ModelRow = {
  id: string;
  provider_id: string;
  display_name: string;
  context_length: number | null;
  input_modalities: string;
  output_modalities: string;
};

const json = (data: unknown, status = 200): Response =>
  new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
      "x-content-type-options": "nosniff"
    }
  });

const corsHeaders = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "GET, OPTIONS",
  "access-control-allow-headers": "authorization, content-type"
};

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    if (request.method === "GET" && url.pathname === "/health") {
      return json({ status: "ok", service: "faihub-api", stage: "foundation" });
    }

    if (request.method === "GET" && url.pathname === "/v1/models") {
      try {
        const result = await env.DB.prepare(
          `SELECT id, provider_id, display_name, context_length,
                  input_modalities, output_modalities
           FROM models
           WHERE enabled = 1
           ORDER BY provider_id, id`
        ).all<ModelRow>();

        return json({
          object: "list",
          data: result.results.map((model) => ({
            id: model.id,
            object: "model",
            name: model.display_name,
            provider: model.provider_id,
            context_length: model.context_length,
            input_modalities: JSON.parse(model.input_modalities),
            output_modalities: JSON.parse(model.output_modalities)
          }))
        });
      } catch {
        return json({ error: { type: "service_unavailable", message: "Model catalogue is not initialized." } }, 503);
      }
    }

    if (url.pathname.startsWith("/v1/")) {
      return json({
        error: {
          type: "not_implemented",
          message: "This API route is not enabled yet. FaiHub is under development."
        }
      }, 501);
    }

    return json({ error: { type: "not_found", message: "Route not found." } }, 404);
  }
};

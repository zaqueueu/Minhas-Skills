// Lembrança automática no OpenCode: a cada pedido, consulta a memória e entrega o que for relevante.
// Instalado por memoria-pcs.mjs, que troca os dois caminhos abaixo.
import { spawn } from "node:child_process";

const NODE = "__NODE__";
const PROGRAMA = "__PROGRAMA__";

function lembrar(entrada: object): Promise<string> {
  return new Promise((resolver) => {
    let saida = "";
    const fim = (texto: string) => { clearTimeout(limite); resolver(texto); };
    const p = spawn(NODE, [PROGRAMA, "lembrar"], { stdio: ["pipe", "pipe", "ignore"], windowsHide: true });
    const limite = setTimeout(() => { p.kill(); resolver(""); }, 5000);
    p.on("error", () => fim(""));
    p.stdin.on("error", () => {});
    p.stdout.setEncoding("utf8").on("data", (t: string) => { saida += t; });
    p.on("close", () => {
      try { fim(JSON.parse(saida).hookSpecificOutput.additionalContext); } catch { fim(""); }
    });
    p.stdin.end(JSON.stringify(entrada));
  });
}

export const MemoriaPcs = async ({ directory }: { directory: string }) => {
  const inicio = new Map<string, Promise<string>>();
  const pedido = new Map<string, Promise<string>>();
  return {
    "chat.message": async (input: any, output: any) => {
      const id = input?.sessionID;
      if (!id) return;
      const base = { session_id: id, cwd: directory, ia: "open-code" };
      if (!inicio.has(id)) inicio.set(id, lembrar({ ...base, hook_event_name: "SessionStart" }));
      const prompt = (output?.parts ?? []).filter((p: any) => p?.type === "text" && !p.synthetic).map((p: any) => p.text).join("\n");
      pedido.set(id, lembrar({ ...base, hook_event_name: "UserPromptSubmit", prompt }));
    },
    "experimental.chat.system.transform": async (input: any, output: any) => {
      const id = input?.sessionID;
      if (!id) return;
      for (const texto of [await inicio.get(id), await pedido.get(id)]) if (texto) output.system.push(texto);
    },
  };
};

export default MemoriaPcs;

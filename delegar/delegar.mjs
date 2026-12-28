#!/usr/bin/env node
// Ponte entre o Claude e o OpenCode: manda uma tarefa simples para um modelo gratuito.
// O OpenCode trabalha numa cópia que só tem os arquivos escolhidos; o resultado volta para a pasta real.
import { spawn, spawnSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { parseArgs } from "node:util";

const BASE = process.env.DELEGAR_BASE || path.join(os.homedir(), ".delegar-opencode");
const TAREFAS = path.join(BASE, "tarefas");
const REGISTRO = path.join(BASE, "registro.jsonl");
const DESLIGADO = path.join(BASE, "DESLIGADO");
const COTA = path.join(BASE, "cota-volta-em.txt");
// Só entram modelos gratuitos cuja página oficial diz, por escrito, que não guardam nem treinam com os dados.
const FONTE = "https://opencode.ai/docs/zen/, conferida em 28/12/2026";
const DESTINO = "servidores do OpenCode Zen, nos EUA ou na União Europeia; não guarda nem treina com os dados";
const MODELOS = { "opencode/deepseek-v4.1-flash-free": DESTINO, "opencode/hy4-flash-free": DESTINO };
const LIMITE = { arquivos: 100, bytes: 1_000_000, instrucao: 8000, diff: 40, diffAprovado: 15, resposta: 6000 };

const NOME_SECRETO = /(^|[\\/])(\.env(?!\.example$)[^\\/]*|\.npmrc|\.netrc|id_(rsa|ed25519)[^\\/]*|[^\\/]*(credential|secret|senha)[^\\/]*|[^\\/]*\.(key|pem|pfx|p12|kdbx))$/i;
const TEXTO_SECRETO = [
  /-----BEGIN [A-Z ]*PRIVATE KEY-----/,
  /\b(sk-[\w-]{16,}|gh[pousr]_\w{20,}|github_pat_\w{20,}|AKIA[0-9A-Z]{16}|AIza[\w-]{30,}|xox[abprs]-[\w-]{10,}|nvapi-[\w-]{20,})/,
  /\beyJ[\w-]{10,}\.[\w-]{10,}\.[\w-]+/,
  /\bBearer\s+[\w.~+/-]{16,}/i,
  /\w*(password|passwd|senha|api[_-]?key|token|secret|segredo)\w*["']?\s*[:=]\s*["'][^"'\s]{6,}["']/i,
  /^\s*\w*(PASSWORD|SENHA|API_?KEY|TOKEN|SECRET)\w*\s*=\s*[^\s"'(]{8,}\s*$/m,
  /\w+:\/\/[^\s/:@]+:[^\s/@]+@/,
];

class Recusa extends Error {}
const recusar = (m) => { throw new Recusa(m); };
const sha = (b) => crypto.createHash("sha256").update(b).digest("hex");
const ler = (f) => (fs.existsSync(f) ? fs.readFileSync(f) : null);
const eventos = () => (ler(REGISTRO)?.toString("utf8") ?? "").split("\n").filter(Boolean).map((l) => JSON.parse(l));
const registrar = (e) => fs.appendFileSync(REGISTRO, JSON.stringify({ quando: new Date().toISOString(), ...e }) + "\n");

function conferirLigado() {
  if (fs.existsSync(DESLIGADO)) recusar("a delegação está desligada. O Claude faz.");
  const volta = new Date(ler(COTA)?.toString().trim() ?? 0);
  if (volta > new Date()) recusar(`a cota gratuita do OpenCode acabou e volta por volta de ${volta.toLocaleString("pt-BR")}. O Claude faz.`);
}

function acharOpencode() {
  if (process.env.OPENCODE_CLI) return process.env.OPENCODE_CLI;
  const pasta = path.join(process.env.APPDATA || "", "ai.opencode.desktop", "cli");
  const versoes = fs.existsSync(pasta) ? fs.readdirSync(pasta) : [];
  versoes.sort((a, b) => b.localeCompare(a, undefined, { numeric: true }));
  for (const v of versoes) {
    const exe = path.join(pasta, v, "opencode-cli.exe");
    if (fs.existsSync(exe)) return exe;
  }
  const achado = spawnSync(process.platform === "win32" ? "where.exe" : "which", ["opencode"], { encoding: "utf8" });
  const exe = achado.stdout?.split(/\r?\n/).find((l) => process.platform !== "win32" || /\.exe$/i.test(l));
  return exe || recusar("não achei o OpenCode neste computador.");
}

// Configuração própria: sem plugins (o de memória juntaria trechos de outras conversas), sem MCP e sem terminal.
function ambiente() {
  const pasta = path.join(BASE, "config", "opencode");
  fs.mkdirSync(pasta, { recursive: true });
  const regra = (action, effect, resource = "*") => ({ action, resource, effect });
  fs.writeFileSync(path.join(pasta, "opencode.json"), JSON.stringify({
    $schema: "https://opencode.ai/config.json",
    update: "disable", share: "disabled", snapshots: false,
    agents: {
      ponte: {
        mode: "primary",
        description: "Executa uma tarefa simples passada pelo Claude",
        system: "Você executa tarefas simples e bem definidas nos arquivos da pasta atual. Faça só o que foi pedido, em todos os lugares onde se aplica, sem mudar mais nada: preserve formatação, comentários e comportamento. Não há terminal. Antes de terminar, procure com grep se sobrou algum caso. Se algo estiver ambíguo ou impossível, diga em vez de adivinhar. Termine com no máximo 3 linhas em português, sem repetir o conteúdo dos arquivos, a não ser que a tarefa peça um texto como resposta.",
        permissions: [
          regra("*", "deny"), ...["read", "edit", "glob", "grep"].map((a) => regra(a, "allow")),
          regra("external_directory", "deny"),
        ],
      },
    },
  }, null, 2));
  const env = { ...process.env, XDG_CONFIG_HOME: path.join(BASE, "config"), OPENCODE_DISABLE_CLAUDE_CODE: "1", OPENCODE_DISABLE_PROJECT_CONFIG: "1" };
  for (const n of Object.keys(env)) if (/^(CLAUDE|ANTHROPIC|OPENCODE_CONFIG)/.test(n)) delete env[n];
  return env;
}

function conferirSegredos(nome, texto) {
  const re = TEXTO_SECRETO.find((r) => r.test(texto));
  if (re) recusar(`parece haver senha ou chave em ${nome}, linha ${texto.slice(0, texto.search(re)).split("\n").length}. Nada foi enviado.`);
}

function conferirProjeto(pasta, instrucao) {
  const remoto = spawnSync("git", ["-C", pasta, "remote", "-v"], { encoding: "utf8" }).stdout || "";
  if (/finan/i.test(pasta) || /finan/i.test(remoto)) recusar("projeto finan: só com liberação do usuário. Nada foi enviado.");
  if (instrucao.length > LIMITE.instrucao) recusar(`instrução com mais de ${LIMITE.instrucao} letras; ponha o material num arquivo.`);
  conferirSegredos("instrução", instrucao);
}

function escolher(pasta, padroes) {
  const ignorar = /(^|[\\/])(node_modules|\.git|\.venv|dist|build)([\\/]|$)/;
  const nomes = new Set();
  for (const p of padroes) {
    const achados = fs.globSync(p, { cwd: pasta, exclude: (n) => /^(node_modules|\.git)$/.test(n.name ?? n) })
      .filter((n) => !ignorar.test(n) && fs.statSync(path.join(pasta, n)).isFile());
    if (!achados.length) recusar(`nenhum arquivo combina com "${p}".`);
    achados.forEach((n) => nomes.add(path.normalize(n)));
  }
  if (nomes.size > LIMITE.arquivos) recusar(`${nomes.size} arquivos; o limite é ${LIMITE.arquivos}. Divida a tarefa.`);
  let total = 0;
  for (const n of nomes) {
    const real = fs.realpathSync(path.join(pasta, n));
    if (path.relative(pasta, real).startsWith("..") || path.isAbsolute(path.relative(pasta, real))) recusar(`${n} fica fora da pasta da tarefa.`);
    if (NOME_SECRETO.test(n)) recusar(`${n} parece guardar senha ou chave. Nada foi enviado.`);
    const dados = fs.readFileSync(real);
    if (dados.includes(0)) recusar(`${n} não é arquivo de texto.`);
    if ((total += dados.length) > LIMITE.bytes) recusar("arquivos grandes demais para uma tarefa só (limite de 1 MB). Divida.");
    conferirSegredos(n, dados.toString("utf8"));
  }
  return [...nomes];
}

function chamar({ copia, modelo, mensagem, sessao, minutos }) {
  // O OpenCode escolhe a pasta pela variável PWD, e não pela pasta em que é iniciado.
  const args = ["run", "--standalone", "--archived", "--auto", "--format", "json", "--agent", "ponte", "-m", modelo, "--title", "Tarefa do Claude"];
  if (sessao) args.push("--session", sessao);
  return new Promise((resolver) => {
    const r = { textos: [], erros: [], tokens: 0, custo: 0, sessao };
    const p = spawn(acharOpencode(), [...args, mensagem], { cwd: copia, env: { ...ambiente(), PWD: copia }, stdio: ["ignore", "pipe", "pipe"], windowsHide: true });
    const limite = setTimeout(() => {
      r.demorou = true;
      r.erros.push(`passou de ${minutos} min`);
      if (process.platform === "win32") spawnSync("taskkill", ["/PID", String(p.pid), "/T", "/F"]); else p.kill("SIGKILL");
    }, minutos * 60_000);
    let resto = "", avisos = "";
    const linha = (l) => {
      let e; try { e = JSON.parse(l); } catch { return; }
      r.sessao ||= e.sessionID;
      if (e.type === "text") r.textos.push(e.part.text);
      const alvo = e.type === "tool_use" && e.part.state?.status === "completed" && e.part.state.input?.path;
      if (alvo && /^(\.\.([\\/]|$)|[a-z]:|\/)/i.test(path.relative(copia, path.resolve(copia, alvo)))) {
        r.erros.push(`mexeu fora da cópia (${e.part.tool} em ${alvo}): pare de delegar e avise o usuário`);
        p.kill();
      }
      if (e.type === "error" && e.error?.type === "provider.free-limit") {
        // A cota gratuita é uma só para todos os modelos: não adianta tentar outro.
        r.cota = new Date(Date.now() + (e.error.retryAfterMs ?? 3_600_000));
        r.erros.push(`acabou a cota gratuita do OpenCode; volta por volta de ${r.cota.toLocaleString("pt-BR")}`);
      } else if (e.type === "error") r.erros.push(JSON.stringify(e.error ?? e).slice(0, 300));
      if (e.type === "step_finish") {
        const t = e.part.tokens;
        r.tokens += t.input + t.output + t.reasoning + t.cache.read + t.cache.write;
        r.custo += e.part.cost;
        r.fim = e.part.reason;
      }
    };
    p.stdout.setEncoding("utf8").on("data", (t) => { const ls = (resto + t).split("\n"); resto = ls.pop(); ls.forEach(linha); });
    p.stderr.setEncoding("utf8").on("data", (t) => { avisos += t; });
    p.on("error", (e) => r.erros.push(e.message));
    p.on("close", (codigo) => {
      clearTimeout(limite); linha(resto);
      if (codigo && !r.erros.length) r.erros.push(avisos.trim().slice(-300) || `saiu com código ${codigo}`);
      if (!r.erros.length && r.fim !== "stop") r.erros.push(`parou antes do fim (${r.fim ?? "sem resposta"})`);
      resolver(r);
    });
  });
}

// Num resumo, cada número precisa estar na linha citada (ou, sem citação, em algum lugar dos arquivos).
function numerosSemOrigem(t, resposta) {
  const textos = t.arquivos.map((n) => fs.readFileSync(path.join(t.dir, "base", n), "utf8").split("\n"));
  const numeros = (s) => s.match(/\d+(?:[.,:]\d+)*/g) ?? [];
  const problemas = [];
  for (const item of resposta.split("\n")) {
    const citadas = [...item.matchAll(/\[([\d\s,;–-]+)\]/g)].flatMap((m) => m[1].split(/[,;]/)).map((c) => c.split(/[–-]/).map(Number)).filter(([a]) => a);
    const fonte = new Set(textos.flatMap((ls) => (citadas.length ? citadas.flatMap(([a, b = a]) => ls.slice(Math.max(0, a - 3), b + 2)) : ls)).flatMap(numeros));
    const limpo = item.replace(/\[[\d\s,;–-]+\]/g, "").replace(/^\W*\d+[.)]\s/, "");
    for (const n of numeros(limpo)) if (!fonte.has(n)) problemas.push(`${n} em "${limpo.trim().slice(0, 80)}"`);
  }
  return problemas;
}

function listar(pasta) {
  return fs.readdirSync(pasta, { recursive: true, withFileTypes: true }).filter((d) => d.isFile())
    .map((d) => path.relative(pasta, path.join(d.parentPath, d.name)));
}

// Leva para a pasta real só o que mudou na cópia, sem passar por cima do que mudou lá enquanto isso.
function aplicar(t) {
  const copia = path.join(t.dir, "copia"), mudou = [];
  for (const n of listar(copia)) {
    let novo = fs.readFileSync(path.join(copia, n));
    const base = ler(path.join(t.dir, "base", n)), antes = ler(path.join(t.dir, "antes", n)), atual = ler(path.join(t.pasta, n));
    if (base && base.includes("\r\n") && !/[^\r]\n/.test(base.toString("latin1"))) novo = Buffer.from(novo.toString("latin1").replace(/\r?\n/g, "\r\n"), "latin1");
    if (base?.equals(novo)) continue;
    if (atual ? !base?.equals(atual) : base) recusar(`${n} mudou na pasta real durante a tarefa. Nada foi aplicado; o resultado está em ${copia}.`);
    mudou.push({ n, novo, nasceu: !antes });
  }
  if (t.ler && mudou.length) recusar(`a tarefa era só de leitura, mas ${mudou.length} arquivo(s) mudaram na cópia. Nada foi aplicado.`);
  for (const { n, novo } of mudou) {
    for (const raiz of [t.pasta, path.join(t.dir, "base")]) {
      fs.mkdirSync(path.dirname(path.join(raiz, n)), { recursive: true });
      fs.writeFileSync(path.join(raiz, n), novo);
    }
    t.depois[n] = sha(novo);
  }
  return mudou;
}

function mostrarDiff(t, limite) {
  const r = spawnSync("git", ["-c", "core.autocrlf=false", "-c", "core.quotepath=false", "diff", "--no-index", "--no-color", "-U0", "antes", "base"], { cwd: t.dir, encoding: "utf8", maxBuffer: 5e7 });
  fs.writeFileSync(path.join(t.dir, "mudancas.diff"), r.stdout);
  const linhas = r.stdout.split("\n").filter((l) => l && !/^(diff|index|---|@@|new file|deleted)/.test(l));
  const mais = linhas.filter((l) => /^\+(?!\+\+ )/.test(l)).length, menos = linhas.filter((l) => l[0] === "-").length;
  console.log(`mudou: ${Object.keys(t.depois).length} arquivo(s), +${mais} -${menos} linhas`);
  linhas.slice(0, limite).forEach((l) => console.log(l.replace(/^\+\+\+ "?b\/base\//, "# ").slice(0, 160)));
  if (linhas.length > limite) console.log(`... mais ${linhas.length - limite} linhas em ${path.join(t.dir, "mudancas.diff")}`);
}

async function executar(t, mensagem, modelos) {
  const inicio = Date.now();
  let r, tokens = 0;
  for (const modelo of modelos) {
    t.modelo = modelo;
    console.log(`envio: ${t.arquivos.length} arquivo(s) para ${modelo} | custo zero | ${MODELOS[modelo]}`);
    r = await chamar({ copia: path.join(t.dir, "copia"), modelo, mensagem, sessao: t.sessao, minutos: t.minutos });
    tokens += r.tokens;
    if (r.custo > 0) r.erros.push(`o modelo ${modelo} cobrou US$ ${r.custo}: pare e avise o usuário`);
    if (r.cota) fs.writeFileSync(COTA, r.cota.toISOString());
    if (!r.erros.length || r.custo > 0 || r.cota || r.demorou) break;
    console.log(`${modelo} falhou: ${r.erros.join("; ")}`);
    if (!t.sessao) prepararCopia(t);
  }
  const segundos = Math.round((Date.now() - inicio) / 1000);
  let estado = "falhou", motivo = r.erros.join("; ");
  if (!r.erros.length) {
    t.sessao = r.sessao;
    try {
      const mudou = aplicar(t);
      estado = "entregue";
      if (!t.ler && !mudou.length) { estado = "falhou"; motivo = "não mudou nenhum arquivo"; }
    } catch (e) { if (!(e instanceof Recusa)) throw e; motivo = e.message; }
  }
  console.log(`tarefa ${t.id}: ${estado}${motivo ? ` (${motivo})` : ""} | ${t.modelo} | ${segundos}s`);
  if (r.textos.length) console.log(`resposta: ${r.textos.at(-1).trim().slice(0, t.ler ? LIMITE.resposta : 500)}`);
  if (estado === "entregue" && t.conferir) {
    const c = spawnSync(t.conferir, { cwd: t.pasta, shell: true, encoding: "utf8", timeout: 120_000, windowsHide: true });
    estado = c.status === 0 ? "aprovada" : "reprovada";
    console.log(`conferência: ${estado}`);
    if (c.status !== 0) console.log(`${c.stdout ?? ""}${c.stderr ?? ""}`.trim().slice(-1500));
  }
  if (estado === "entregue" && t.ler) {
    const p = numerosSemOrigem(t, r.textos.at(-1) ?? "");
    console.log(p.length ? `números que não achei na linha citada: ${p.slice(0, 10).join("; ")}` : "números: todos estão nas linhas citadas. Falta conferir o sentido");
    if (p.length) estado = "reprovada";
  } else if (estado === "entregue") console.log("conferência: NÃO FEITA. Sem --conferir, revise as mudanças antes de aceitar");
  // Com o teste aprovado, uma amostra das mudanças basta para o Claude conferir.
  if (Object.keys(t.depois).length) mostrarDiff(t, estado === "aprovada" ? LIMITE.diffAprovado : LIMITE.diff);
  t.estado = estado;
  fs.writeFileSync(path.join(t.dir, "tarefa.json"), JSON.stringify(t, null, 2));
  registrar({ id: t.id, chave: t.chave, vez: t.vez, estado, motivo: motivo || undefined, projeto: path.basename(t.pasta), arquivos: t.arquivos.length, mudados: Object.keys(t.depois).length, modelo: t.modelo, tokens, segundos });
  if (["falhou", "reprovada"].includes(estado)) {
    console.log(t.vez === 1 && t.sessao ? `próximo passo: devolver ${t.id} "<o que está errado>"` : `próximo passo: desfazer ${t.id} se for preciso e o Claude assume`);
    process.exitCode = 1;
  }
}

function prepararCopia(t) {
  // O Windows pode segurar a pasta por um instante depois que o OpenCode fecha.
  fs.rmSync(path.join(t.dir, "copia"), { recursive: true, force: true, maxRetries: 10, retryDelay: 200 });
  for (const sub of ["copia", "antes", "base"]) {
    fs.mkdirSync(path.join(t.dir, sub), { recursive: true });
    for (const n of t.arquivos) {
      fs.mkdirSync(path.dirname(path.join(t.dir, sub, n)), { recursive: true });
      fs.copyFileSync(path.join(t.pasta, n), path.join(t.dir, sub, n));
    }
  }
}

function abrir(id) {
  if (!/^[\w-]+$/.test(id ?? "")) recusar("diga o número da tarefa.");
  const dir = path.join(TAREFAS, id);
  if (!fs.existsSync(path.join(dir, "tarefa.json"))) recusar(`não achei a tarefa ${id}.`);
  return { ...JSON.parse(fs.readFileSync(path.join(dir, "tarefa.json"), "utf8")), dir };
}

function limparAntigas() {
  for (const id of fs.readdirSync(TAREFAS)) {
    const dir = path.join(TAREFAS, id);
    if (Date.now() - fs.statSync(dir).mtimeMs > 14 * 86_400_000) try { fs.rmSync(dir, { recursive: true, force: true }); } catch { /* em uso: fica para a próxima */ }
  }
}

function conferirAutorizacao(op) {
  if (!op.autorizado) recusar("falta a autorização do usuário. Pergunte antes e só use --autorizado se ele disser sim a este envio. Nada foi enviado.");
}

const COMANDOS = {
  async mandar(op, [instrucao]) {
    conferirLigado();
    conferirAutorizacao(op);
    if (!instrucao || !op.arquivos?.length) recusar('uso: mandar --autorizado --arquivos "src/**/*.js" [--pasta P] [--ler] [--conferir "comando"] "instrução"');
    const pasta = fs.realpathSync(op.pasta ?? process.cwd());
    if (pasta === fs.realpathSync(os.homedir()) || pasta === path.parse(pasta).root) recusar("escolha a pasta do projeto, não a pasta do usuário nem o disco inteiro.");
    if (op.modelo && !Object.hasOwn(MODELOS, op.modelo)) recusar(`modelo fora da lista. Pago ou com outro destino dos dados, só com o usuário. Lista: ${Object.keys(MODELOS).join(", ")}`);
    if (!op["liberado-pelo-usuario"]) conferirProjeto(pasta, instrucao);
    const arquivos = escolher(pasta, op.arquivos);
    const chave = sha([pasta, instrucao, ...arquivos].join("\n")).slice(0, 12);
    if (eventos().some((e) => e.chave === chave && e.vez === 2 && ["falhou", "reprovada"].includes(e.estado))) recusar("esta tarefa já falhou duas vezes. O Claude assume.");
    limparAntigas();
    const id = new Date().toISOString().slice(5, 16).replace(/\D/g, "") + "-" + crypto.randomBytes(2).toString("hex");
    const t = { id, chave, dir: path.join(TAREFAS, id), pasta, arquivos, ler: !!op.ler, conferir: op.conferir, minutos: Number(op.minutos ?? 4), vez: 1, depois: {} };
    prepararCopia(t);
    await executar(t, `Tarefa${t.ler ? " (só leitura: não mude arquivos)" : ""}:\n${instrucao}${t.ler ? "\nEm cada item, cite entre colchetes a linha do original que o comprova, assim: [120] ou [120-125]." : ""}\n\nArquivos:\n${arquivos.map((n) => n.replaceAll("\\", "/")).join("\n")}`, op.modelo ? [op.modelo] : Object.keys(MODELOS));
  },
  async devolver(op, [id, problema]) {
    conferirLigado();
    conferirAutorizacao(op);
    const t = abrir(id);
    if (!problema) recusar("diga o que está errado.");
    if (t.vez > 1) recusar("já foi devolvida uma vez. Agora o Claude assume.");
    if (!t.sessao) recusar("o OpenCode não chegou a responder. O Claude assume.");
    conferirSegredos("instrução", problema);
    t.vez = 2;
    await executar(t, `O resultado foi conferido e ainda tem problema. Corrija só isto:\n${problema}`, [t.modelo]);
  },
  desfazer(op, [id]) {
    const t = abrir(id), nomes = Object.keys(t.depois);
    for (const n of nomes) {
      const atual = ler(path.join(t.pasta, n));
      if (!atual || sha(atual) !== t.depois[n]) recusar(`${n} mudou depois da tarefa. Nada foi desfeito; o original está em ${path.join(t.dir, "antes")}.`);
    }
    for (const n of nomes) {
      const antes = ler(path.join(t.dir, "antes", n));
      if (antes) fs.writeFileSync(path.join(t.pasta, n), antes); else fs.rmSync(path.join(t.pasta, n));
    }
    fs.writeFileSync(path.join(t.dir, "tarefa.json"), JSON.stringify({ ...t, depois: {}, vez: 2 }, null, 2));
    registrar({ id: t.id, estado: "desfeita" });
    console.log(`tarefa ${t.id}: ${nomes.length} arquivo(s) voltaram ao que eram.`);
  },
  medir() {
    const tarefas = new Map();
    for (const e of eventos()) {
      const t = tarefas.get(e.id) ?? { tokens: 0, segundos: 0 };
      tarefas.set(e.id, { ...t, ...e, tokens: t.tokens + (e.tokens ?? 0), segundos: t.segundos + (e.segundos ?? 0) });
    }
    const todas = [...tarefas.values()], conta = {};
    todas.forEach((t) => { const c = t.estado + (t.vez === 2 ? " após devolver" : ""); conta[c] = (conta[c] ?? 0) + 1; });
    const soma = (c) => todas.reduce((s, t) => s + t[c], 0);
    console.log(`${todas.length} tarefa(s): ${Object.entries(conta).map(([c, n]) => `${n} ${c}`).join(", ") || "nenhuma"}`);
    console.log(`OpenCode: ${soma("tokens").toLocaleString("pt-BR")} tokens, ${soma("segundos")}s, custo zero`);
    todas.slice(-10).forEach((t) => console.log(`${t.id} ${t.estado} | ${t.projeto} | ${t.arquivos} arq. | ${t.tokens} tokens | ${t.segundos}s | ${t.modelo}`));
  },
  modelos() {
    for (const [m, destino] of Object.entries(MODELOS)) console.log(`${m} | custo zero | ${destino}`);
    console.log(`Fonte: ${FONTE}. Qualquer outro modelo é recusado.`);
  },
  desligar() { fs.writeFileSync(DESLIGADO, ""); console.log("Delegação desligada. O Claude faz tudo."); },
  ligar() { fs.rmSync(DESLIGADO, { force: true }); console.log("Delegação ligada."); },
};

try {
  const { values, positionals: [comando, ...resto] } = parseArgs({
    allowPositionals: true,
    options: {
      pasta: { type: "string" }, arquivos: { type: "string", multiple: true }, ler: { type: "boolean" }, conferir: { type: "string" },
      modelo: { type: "string" }, minutos: { type: "string" }, "liberado-pelo-usuario": { type: "boolean" }, autorizado: { type: "boolean" },
    },
  });
  fs.mkdirSync(TAREFAS, { recursive: true });
  if (!Object.hasOwn(COMANDOS, comando ?? "")) recusar(`comandos: ${Object.keys(COMANDOS).join(", ")}`);
  await COMANDOS[comando](values, resto);
} catch (e) {
  if (!(e instanceof Recusa) && !e.code?.startsWith?.("ERR_PARSE_ARGS")) throw e;
  console.error(`recusado: ${e.message}`);
  process.exitCode = 2;
}

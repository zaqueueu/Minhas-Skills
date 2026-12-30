---
name: atualizar-skills
description: Deixa as skills do usuário iguais em todos os computadores, usando o GitHub. Recebe as skills novas, editadas, renomeadas ou apagadas em outro computador, refaz os links no Claude Code, no Codex e no OpenCode, e envia as que foram mudadas aqui. Use quando o usuário trocar de computador, voltar para o principal ou quiser as mesmas skills em todos. Aciona com pedidos como "atualiza minhas skills", "sincroniza as skills", "troquei de computador", "puxa as skills do GitHub", "manda minhas skills pro GitHub", "minhas skills estão iguais?". Não use para atualizar dependências nem repositórios de outros projetos.
---

# Atualizar skills

O GitHub (`zaqueueu/Minhas-Skills`, ramo `main`) é a versão oficial. Cada computador
tem um clone, e as IAs leem as skills dele por links. O que não foi enviado ao GitHub
não chega ao outro computador.

## 1. Receber

Rode o script que está na pasta desta skill:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.claude\skills\atualizar-skills\atualizar.ps1"
```

No Codex ou no OpenCode, use a pasta de skills deles. Para só ver a situação, sem mudar
nada, acrescente `-Conferir`.

Ele baixa as novidades, cria os links das skills novas, tira os das que saíram e
atualiza o programa da memória, se estiver instalado. Nunca envia nem descarta nada.

## 2. Enviar o que mudou aqui

Só se o script terminar com `FALTA ENVIAR`. Trabalhe na pasta mostrada em `Pasta:`.

1. Leia `git status` e o diff completo, incluindo os arquivos novos. O repositório é
   **público**: não pode entrar senha, chave, dado de cliente nem conversa da memória.
2. Confira se cada skill tem `SKILL.md` com `name:` igual ao nome da pasta. Skill nova
   ou renomeada também precisa estar na tabela do `README.md`.
3. Faça o commit seguindo a skill `git`, só com os arquivos das skills.
4. Antes do push, rode `bash git/scripts/pre-push-check.sh`.
5. Se a verificação passar, faça o push sem perguntar e conte o que foi enviado. Se ela
   acusar algo, ou o diff tiver dado que não pode ficar público, não envie e avise.
6. Rode o script de novo. Só está pronto quando ele disser `Tudo igual ao GitHub`.

## Quando ele parar

O script diz `PAROU:` e o motivo.

- **Novidades dos dois lados:** faça o commit das mudanças daqui e rode de novo.
- **A mesma parte mudou nos dois computadores:** compare com `git diff HEAD...origin/main`
  e junte mantendo as duas intenções. Se elas se contradizem, pergunte qual vale.
- **Outro ramo:** veja o que há nele antes de voltar para o `main`.
- **Sem acesso ao GitHub:** confira a internet. Se for login, o usuário roda
  `gh auth login`.
- **Não é um clone:** clone o repositório numa pasta definitiva e rode o `instalar.ps1`
  dele. Só apague a pasta antiga com o OK do usuário.

Nunca use `reset --hard`, `checkout -- .`, `clean`, `stash` ou `push --force` para
resolver: isso pode apagar uma skill que só existe neste computador.

## Fechar

Diga quais skills chegaram, mudaram ou saíram, se algo foi enviado e se ainda falta
algo. Se mudou alguma coisa, peça para reabrir as IAs.

Se o usuário está saindo deste computador, enviar é o que importa. Se acabou de chegar
e falta algo, talvez o outro ainda não tenha enviado: diga isso.

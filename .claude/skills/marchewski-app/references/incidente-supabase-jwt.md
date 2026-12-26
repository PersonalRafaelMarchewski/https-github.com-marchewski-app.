# Incidente: "JWT issued at future" (PGRST303) — dez/2026

## Sintoma
Toda consulta autenticada ao Supabase (service role, sessão de usuário, cron)
volta `401 {"code":"PGRST303","message":"JWT issued at future"}`. O app não
quebra visualmente — as páginas carregam normal, só que com tudo vazio/zerado
("Nenhum aluno cadastrado ainda", "0" em todo lugar), porque cada página
engole o erro da consulta e cai no estado de "sem dado".

Confirme que é isso mesmo antes de seguir o resto deste runbook:
```bash
node -e "
require('dotenv').config({ path: '.env.local' });
fetch(process.env.NEXT_PUBLIC_SUPABASE_URL + '/rest/v1/students?select=id&limit=1', {
  headers: { apikey: process.env.SUPABASE_SERVICE_ROLE_KEY, Authorization: 'Bearer ' + process.env.SUPABASE_SERVICE_ROLE_KEY }
}).then(async r => console.log(r.status, await r.text()));
"
```

## O que NÃO é a causa (já descartado em dez/2026)
- **Não** é a chave de serviço estar velha/vazada — regenerar a `service_role`
  (ou criar uma `sb_secret_...` nova) não resolve, o erro é idêntico na chave
  nova.
- **Não** é desincronia de relógio local — o header `Date` da resposta da
  Supabase bate com o relógio da máquina local (diferença de segundos).
- **Não** é um incidente geral da Supabase — o status.supabase.com mostra
  "fully operational" / 100% uptime o tempo todo; o bug é específico desse
  projeto e invisível no monitoramento público deles.
- **Não** é RLS mal escrita — as políticas (`trainer_id = auth.uid()`) estão
  corretas; o problema é na camada de validação do JWT antes mesmo de chegar
  na RLS.

## Causa real
Bug de infraestrutura específico da instância desse projeto na Supabase
(provavelmente relógio dessincronizado no compute node do PostgREST). Afeta
igualmente a chave de serviço e sessões de usuário reais — qualquer
autenticação vira "token emitido no futuro".

## Correção que funcionou
**Project Settings → General → Project availability → Restart project.**
Isso força a Supabase a realocar o projeto pra uma instância nova. Em
dez/2026 resolveu em ~2 minutos, sem precisar mexer em código, chave ou RLS.

Passo a passo:
1. https://supabase.com/dashboard/project/ksxkuwmztcsakuwwamvl/settings/general
2. "Restart project" → confirma no modal (`Restarting can take a few
   minutes. Your project will be offline while it restarts.`)
3. Espera ~1-2 min e testa de novo com o comando acima — deve voltar `200`.
4. Confirma no app de verdade (não só na API) antes de dar por resolvido.

Se o restart não resolver, aí sim é caso de chamado pro suporte da Supabase
(dashboard → Help → novo chamado), citando o project ref
`ksxkuwmztcsakuwwamvl` e que `service_role` **nova** + sessão de usuário real
falham igual.

## Alerta automático (desde dez/2026)
O cron de lembretes (`app/api/cron/reminders/route.ts`) já roda a cada
minuto via pg_cron — virou também sentinela: se a consulta à Supabase
falhar, manda e-mail pro Rafa (`sendOpsAlertEmail` em `lib/email.ts`), no
máximo a cada 30 min enquanto o erro persistir (gate por `getMinutes() % 30`,
sem precisar guardar estado em lugar nenhum). Depende de duas env vars já
deveriam estar configuradas na Vercel: `RESEND_API_KEY` (já existe, usada no
e-mail de boas-vindas) e **`ALERT_EMAIL`** (nova — e-mail do Rafa; se não
estiver setada, o alerta só não é enviado, não quebra o cron).

## Lição de UX que ficou do incidente
Até dez/2026, só a página "Meus alunos" (`app/(trainer)/dashboard/page.tsx`)
mostrava o erro de consulta na tela. Agenda, Finanças, Dietas e Renovações
destructuravam só `data` (nunca `error`) de cada query, então qualquer falha
de autenticação virava silenciosamente "vazio" em vez de um erro visível —
foi por isso que o Rafa achou que tinha perdido os dados dos alunos. Corrigido
com o componente `components/QueryErrorBanner.tsx`, que todas as páginas de
trainer agora usam: sempre que adicionar uma página nova com consulta ao
Supabase, destructure `error` também e passe pro `QueryErrorBanner`.

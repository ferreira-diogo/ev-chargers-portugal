# Disaster recovery — Supabase
Estado: preparação parcial, NÃO aprovado para failover. 2026-12-16.

## Arquitetura e responsabilidades
Produção: Cloudflare D1 (catálogo), KV (disponibilidade), Worker API e website. GitHub Actions recolhe NAP. Supabase mantém autenticação e uma cópia antiga do catálogo; não é ainda uma réplica sincronizada. Não usar a rotina antiga como segundo escritor KV.

## Estado verificado
Projeto ev-charge-portugal: 90,87 MB de 500 MB; cron 1 desativado; cron ev-backup-retention ativo às 03:15 UTC (histórico 24h, logs 7 dias). Staging vazio. 7052 postos, 10971 conectores e 7 utilizadores verificados após limpeza. Não incluir credenciais no Git.

## Preparação obrigatória
1. Rever scripts import-nap-datex.mjs e importação D1. Reconstruir staging a partir de evChargingInfra; validar mapeamento site_id + point_id e correspondência de IDs antes de promover. Não substituir IDs de utilizadores/favoritos.
2. Criar sincronização unidirecional de catálogo e preços para Supabase, com upsert e validação de cobertura; manter último lote ativo e anterior, incluindo TODOS os lotes referenciados em station_source_links. Não apagar mapeamentos ativos.
3. Separar publicação KV da importação Supabase. Atualizar estado em connectors sem histórico acumulativo; testar feed e preços. Manter cron antigo desligado até validação.
4. Implementar limites: alerta 350 MB, suspensão de importações não essenciais a 400 MB; verificar espaço físico, não apenas contagem de linhas. Validar purga e autovacuum.
5. Preparar API e frontend alternativos fora do Cloudflare, com autenticação/RLS e HTTPS; configurar DNS alternativo independente e testar contratos de API, mapa, preços, login e favoritos. Trocar apenas a DB não resolve falha do Worker/DNS.
6. Definir RPO/RTO com testes reais; propostas: catálogo 24h, disponibilidade 15 min, recuperação 30 min. Não são garantias.

## Switch (apenas após aprovação dos testes)
- Confirmar incidente e distinguir falha D1/KV de falha geral Cloudflare.
- Verificar frescura, cobertura, quota e saúde do Supabase. Se desatualizado, importar/validar antes de servir; indicar indisponibilidade de dados live quando necessário.
- Ativar endpoint alternativo previamente testado, sem alterar autenticação ou expor service role.
- Testar leitura de postos, disponibilidade, preços, login e favoritos; monitorizar erros.
- Não reativar cron 1 sem reconstruir mapeamento e impedir escrita KV concorrente.

## Rollback
Confirmar recuperação Cloudflare e frescura D1/KV; voltar ao endpoint original; testar; desativar quaisquer escritores temporários e preservar dados de utilizadores. Não restaurar snapshots antigos sobre contas.

## Checklist de aceitação
- [ ] Sincronização secundária validada
- [ ] Mapeamento ativo reconstruído
- [ ] Retenção executada e limites testados
- [ ] Endpoint/hosting alternativo operacional
- [ ] Ensaio de switch e rollback com tempos medidos
- [ ] Aprovação para produção

Referências: docs/supabase-to-cloudflare-availability.md; docs/rollback-nap-availability-20260930.md; ev-charge-portugal-github-ready/worker/LIVE_AVAILABILITY_POLICY.md.

# Dúvidas em Aberto

> Estas questões devem ser respondidas antes ou durante o desenvolvimento. Algumas têm sugestão de default para não bloquear o início da implementação.

---

## Operacionais

### OQ-01: Quantas provas existem na gincana?

O campo "prova" na solicitação é texto livre ou um dropdown de provas pré-cadastradas?

**Default sugerido:** texto livre no MVP — mais flexível para o formato da gincana.

**Impacto:** se for dropdown, precisa de CRUD de provas antes do evento.

**Decisão:** ✅ Texto livre — número de provas ainda indefinido, então campo aberto.

---

### OQ-02: Um carro pode receber mais de uma missão simultânea?

Hoje o modelo prevê uma missão ativa por carro. Existe cenário onde um carro carrega duas missões ao mesmo tempo?

**Default sugerido:** não — um carro, uma missão ativa por vez.

**Decisão:** ✅ Sim — um carro pode ter mais de uma missão simultânea. O modelo de dados precisa suportar múltiplas missões ativas por carro.

---

### OQ-03: O que acontece com missão "A caminho" se o carro precisar ser reatribuído?

Ex: carro 03 já está a caminho e precisa ser redirecionado. O sistema deve suportar isso?

**Default sugerido:** Mesa Central pode cancelar a missão atual e abrir nova para o mesmo carro. Não há fluxo automático de redirecionamento.

**Decisão:** ✅ Seguir sugestão — Mesa Central cancela a missão atual e abre nova.

---

### OQ-04: Retornando é obrigatório ou opcional?

O status "Retornando" faz sentido operacionalmente? O carro vai buscar algo e volta, ou vai entregar e não precisa retornar?

**Default sugerido:** opcional — motorista pode ir de "No local" direto para "Concluída".

**Decisão:** ✅ Opcional — motorista pode pular "Retornando" e ir direto para "Concluída".

---

### OQ-05: Existe hierarquia entre Mesas para priorização de solicitações?

Alguma mesa tem prioridade sobre outra? Existe numeração que indique importância?

**Default sugerido:** fila FIFO (primeira a abrir, primeira a ser atendida). Sem priorização automática no MVP.

**Decisão:** ✅ Sem priorização — fila FIFO.

---

## Técnicas

### OQ-06: Qual o período de retenção de posições GPS?

Manter apenas a última posição por carro? Ou guardar histórico intradiário para auditoria?

**Default sugerido:** `UPSERT` sobrescreve a posição anterior — apenas a última posição é mantida. Economiza banco no free tier.

**Impacto:** se quiser replay de rota, precisa de histórico completo (tabela `car_location_history` separada).

**Decisão:** ✅ Seguir sugestão — apenas a última posição por carro (UPSERT).

---

### OQ-07: Push notifications — FCM ou apenas Supabase Realtime?

FCM requer configuração Firebase. Supabase Realtime é mais simples mas só funciona com app aberto (ou web push).

**Default sugerido:** Supabase Realtime no MVP (app aberto) + local notification ao receber via canal. FCM como evolução futura.

**Impacto:** se o motorista fechar o app, não recebe notificação pelo MVP padrão.

**Decisão:** ✅ Apenas Supabase Realtime — sem FCM no MVP.

---

### OQ-08: Motorista pode encerrar GPS manualmente?

Deve existir um toggle "Estou disponível" que liga/desliga o tracking?

**Default sugerido:** GPS ativo quando app aberto, inativo quando fechado. Botão "Encerrar turno" opcional na tela inicial.

**Decisão:** ✅ Seguir sugestão — GPS ativo com app aberto, botão "Encerrar turno" opcional.

---

### OQ-09: O link do Maps é obrigatório ou opcional?

Líderes sempre têm o link do Maps para o destino?

**Default sugerido:** opcional — muitas vezes o destino é descrito por endereço e o motorista monta a rota. Link facilita mas não é bloqueante.

**Decisão:** ✅ Opcional — nem sempre o líder tem o link disponível.

---

### OQ-10: Existe integração com mapa de Blumenau específica?

Google Maps é suficiente ou existe necessidade de mapa offline?

**Default sugerido:** Google Maps via `google_maps_flutter` (mobile) e `@react-google-maps/api` (web). Requer API key válida.

**Risco:** custo de API se volume for alto. Free tier do Maps é generoso para este uso.

**Decisão:** ✅ Google Maps é suficiente.

---

## De produto

### OQ-11: Precisa de relatório pós-evento?

Exportar CSV/PDF com todas as missões do dia?

**Default sugerido:** não no MVP. Dados ficam no Supabase e podem ser exportados manualmente se necessário.

**Decisão:** ✅ Sim — relatório pós-evento é necessário. Incluir exportação no escopo.

---

### OQ-12: Múltiplos eventos ou apenas um por vez?

O sistema precisa separar dados por "evento/gincana" ou sempre é um único contexto?

**Default sugerido:** único contexto no MVP. Se houver necessidade de múltiplos eventos, adicionar coluna `event_id` nas tabelas principais.

**Decisão:** ✅ Seguir sugestão — único contexto no MVP.

---

### OQ-13: Líderes de mesa têm login próprio?

Líderes acessam o sistema com seus próprios usuários ou existe um usuário genérico por mesa?

**Default sugerido:** um usuário por líder (email + senha). Mais seguro e permite rastreabilidade de quem abriu cada solicitação.

**Decisão:** ✅ Seguir sugestão — um usuário por líder.

---

### OQ-14: Existe comunicado geral da Mesa Central para todos?

Ex: "Atenção todos os carros: evitem a Rua XV por conta de bloqueio"

**Default sugerido:** não no MVP. WhatsApp cumpre essa função. Pode ser adicionado como "broadcast" em versão futura.

**Decisão:** ✅ Sim — broadcast da Mesa Central para todos é necessário. Incluir no escopo.

---

### OQ-15: O sistema precisa funcionar após o evento para auditoria?

Quanto tempo os dados precisam ser mantidos?

**Default sugerido:** dados ficam no Supabase pelo período gratuito (sem expiração). Não há limpeza automática no MVP.

**Decisão:** ✅ Seguir sugestão — sem limpeza automática, dados ficam no Supabase indefinidamente.

---

## UX

### OQ-16: Feedback de som ao receber missão no mobile?

Vibração e som ao receber nova missão atribuída?

**Default sugerido:** sim — vibração sempre, som com toggle na preferência do usuário.

**Decisão:** ✅ Sim — vibração sempre + som com toggle.

---

### OQ-17: Tema claro ou escuro?

**Default sugerido:** escuro como padrão (melhor legibilidade em evento/campo). Sem suporte a claro no MVP.

**Decisão:** ✅ Seguir sugestão — tema escuro como padrão, sem suporte a claro no MVP.

---

## Validações necessárias antes da implementação

- [x] Confirmar número estimado de carros e mesas (dimensionamento) → **~6 carros, número de mesas indefinido**
- [x] Confirmar se FCM é necessário ou Realtime é suficiente → **Apenas Realtime**
- [x] Confirmar se link do Maps é obrigatório no formulário → **Opcional**
- [x] Confirmar modelo de usuários: um por líder vs. usuário genérico por mesa → **Um por líder**
- [x] Decidir retenção de dados GPS (última posição vs. histórico) → **Apenas última posição**
- [ ] Testar API Key do Google Maps no contexto do evento → **pendente — sem processo de teste definido**
- [x] Confirmar dispositivos disponíveis para motoristas → **Android e iOS (modelos desconhecidos)**

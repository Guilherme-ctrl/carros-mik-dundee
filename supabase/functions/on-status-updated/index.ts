import { createClient } from 'jsr:@supabase/supabase-js@2'

// Triggered by a Supabase database webhook on requests UPDATE.
// Creates a status_updated notification for the leader when request status changes.
// Configure in Supabase Dashboard → Database → Webhooks:
//   Table: requests | Events: UPDATE | URL: /functions/v1/on-status-updated

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

const statusLabels: Record<string, string> = {
  open:         'Aberta',
  under_review: 'Em análise',
  car_assigned: 'Carro designado',
  on_the_way:   'A caminho',
  on_site:      'No local',
  returning:    'Retornando',
  completed:    'Concluída',
  cancelled:    'Cancelada',
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { type, record, old_record } = await req.json()

    if (
      type !== 'UPDATE' ||
      record?.status === old_record?.status ||
      !record?.leader_user_id
    ) {
      return new Response('ignored', { status: 200, headers: corsHeaders })
    }

    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const label = statusLabels[record.status] ?? record.status

    await adminClient.from('notifications').insert({
      user_id:    record.leader_user_id,
      request_id: record.id,
      type:       'status_updated',
      title:      'Solicitação atualizada',
      body:       `Sua solicitação mudou para: ${label}.`,
    })

    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})

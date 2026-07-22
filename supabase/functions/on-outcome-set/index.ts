import { createClient } from 'jsr:@supabase/supabase-js@2'

// Triggered by fn_webhook_outcome_set on UPDATE to requests when outcome changes.
// Creates an outcome_set notification for the leader.

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

const outcomeLabels: Record<string, string> = {
  found:     'Achei — alvo encontrado',
  not_found: 'Não achei — alvo não encontrado',
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { type, record, old_record } = await req.json()

    if (
      type !== 'UPDATE' ||
      record?.outcome === old_record?.outcome ||
      record?.outcome == null ||
      !record?.leader_user_id
    ) {
      return new Response('ignored', { status: 200, headers: corsHeaders })
    }

    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const label = outcomeLabels[record.outcome] ?? record.outcome

    await adminClient.from('notifications').insert({
      user_id:    record.leader_user_id,
      request_id: record.id,
      type:       'outcome_set',
      title:      'Resultado da missão',
      body:       label,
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

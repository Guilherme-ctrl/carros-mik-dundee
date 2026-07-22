import { createClient } from 'jsr:@supabase/supabase-js@2'

// Called by the driver app when they tap "Achei".
// Validates JWT, checks the caller is the assigned car's driver,
// then calls set_mission_outcome_found() which atomically sets
// outcome=found, status=completed, releases the car, and inserts history.

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Não autorizado' }),
        { status: 401, headers: corsHeaders },
      )
    }

    const { requestId } = await req.json()
    if (!requestId) {
      return new Response(
        JSON.stringify({ error: 'requestId é obrigatório' }),
        { status: 400, headers: corsHeaders },
      )
    }

    // Resolve caller identity from JWT
    const userClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } },
    )
    const { data: { user }, error: authError } = await userClient.auth.getUser()
    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'Não autorizado' }),
        { status: 401, headers: corsHeaders },
      )
    }

    // Execute atomic DB function (validates driver ownership internally)
    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )
    const { error: rpcError } = await adminClient.rpc('set_mission_outcome_found', {
      p_request_id:     requestId,
      p_driver_user_id: user.id,
    })

    if (rpcError) {
      const status = rpcError.message.includes('Não autorizado') ? 403
        : rpcError.message.includes('não encontrada') ? 404
        : rpcError.message.includes('encerrada') ? 409
        : 500
      return new Response(
        JSON.stringify({ error: rpcError.message }),
        { status, headers: corsHeaders },
      )
    }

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

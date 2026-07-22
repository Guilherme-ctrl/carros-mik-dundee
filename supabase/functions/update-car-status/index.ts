import { createClient } from 'jsr:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

const VALID_STATUSES = ['available', 'on_mission', 'offline', 'unavailable'] as const
type CarStatus = typeof VALID_STATUSES[number]

/**
 * Called when a mission is completed or cancelled to reset car status.
 * Body: { requestId: string } — sets assigned car back to 'available'
 * Body: { carId: string; status: CarStatus } — manual status override (central only)
 */
Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Não autorizado' }), {
        status: 401,
        headers: corsHeaders,
      })
    }

    const callerClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } },
    )

    const { data: { user: caller } } = await callerClient.auth.getUser()
    if (!caller) {
      return new Response(JSON.stringify({ error: 'Não autorizado' }), {
        status: 401,
        headers: corsHeaders,
      })
    }

    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const body = await req.json()

    // Mission completed/cancelled path: reset assigned car to available
    if (body.requestId) {
      const { data: request, error: requestError } = await adminClient
        .from('requests')
        .select('assigned_car_id, status')
        .eq('id', body.requestId)
        .single()

      if (requestError || !request) {
        return new Response(JSON.stringify({ error: 'Solicitação não encontrada' }), {
          status: 404,
          headers: corsHeaders,
        })
      }

      if (!request.assigned_car_id) {
        return new Response(JSON.stringify({ success: true, message: 'Sem carro atribuído' }), {
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        })
      }

      if (!['completed', 'cancelled'].includes(request.status)) {
        return new Response(JSON.stringify({ error: 'Solicitação não está concluída ou cancelada' }), {
          status: 400,
          headers: corsHeaders,
        })
      }

      const { error: updateError } = await adminClient
        .from('cars')
        .update({ operational_status: 'available' })
        .eq('id', request.assigned_car_id)

      if (updateError) {
        return new Response(JSON.stringify({ error: updateError.message }), {
          status: 500,
          headers: corsHeaders,
        })
      }

      return new Response(JSON.stringify({ success: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // Manual status override path: central staff only
    if (body.carId && body.status) {
      const { data: callerRole } = await callerClient
        .from('user_roles')
        .select('role')
        .eq('user_id', caller.id)
        .single()

      if (!['central_admin', 'central_operator'].includes(callerRole?.role ?? '')) {
        return new Response(JSON.stringify({ error: 'Acesso negado' }), {
          status: 403,
          headers: corsHeaders,
        })
      }

      if (!VALID_STATUSES.includes(body.status as CarStatus)) {
        return new Response(JSON.stringify({ error: 'Status inválido' }), {
          status: 400,
          headers: corsHeaders,
        })
      }

      const { error: updateError } = await adminClient
        .from('cars')
        .update({ operational_status: body.status })
        .eq('id', body.carId)

      if (updateError) {
        return new Response(JSON.stringify({ error: updateError.message }), {
          status: 500,
          headers: corsHeaders,
        })
      }

      return new Response(JSON.stringify({ success: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    return new Response(JSON.stringify({ error: 'Parâmetros inválidos' }), {
      status: 400,
      headers: corsHeaders,
    })
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: corsHeaders,
    })
  }
})

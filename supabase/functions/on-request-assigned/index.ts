import { createClient } from 'jsr:@supabase/supabase-js@2'

// Triggered by a Supabase database webhook on requests UPDATE.
// Creates an in-app notification and sends an FCM push to the assigned driver.
// Configure in Supabase Dashboard → Database → Webhooks:
//   Table: requests | Events: UPDATE | URL: /functions/v1/on-request-assigned

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

// Builds a short-lived Google OAuth2 Bearer token from a service-account key.
// Google requires RS256-signed JWTs — the spec comment says HS256 but that is wrong.
async function getFcmAccessToken(clientEmail: string, privateKeyPem: string): Promise<string> {
  const now = Math.floor(Date.now() / 1000)

  const toB64url = (s: string): string =>
    btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '')

  const header  = toB64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }))
  const payload = toB64url(JSON.stringify({
    iss:   clientEmail,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud:   'https://oauth2.googleapis.com/token',
    iat:   now,
    exp:   now + 3600,
  }))

  const sigInput = `${header}.${payload}`

  const pemBody  = privateKeyPem.replace(/-----[^-]+-----/g, '').replace(/\s/g, '')
  const keyBytes = Uint8Array.from(atob(pemBody), c => c.charCodeAt(0))

  const key = await crypto.subtle.importKey(
    'pkcs8', keyBytes.buffer,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false, ['sign'],
  )

  const sigBytes = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(sigInput),
  )
  const sig = btoa(String.fromCharCode(...new Uint8Array(sigBytes)))
    .replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '')

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${sigInput}.${sig}`,
    }),
  })
  const { access_token } = await res.json()
  return access_token
}

async function sendFcmPush(opts: {
  projectId:   string
  token:       string
  title:       string
  body:        string
  data:        Record<string, string>
  accessToken: string
}): Promise<void> {
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${opts.projectId}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization:  `Bearer ${opts.accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        message: {
          token:        opts.token,
          notification: { title: opts.title, body: opts.body },
          data:         opts.data,
          android:      { priority: 'high' },
          apns:         { headers: { 'apns-priority': '10' } },
        },
      }),
    },
  )
  if (!res.ok) {
    throw new Error(`FCM ${res.status}: ${await res.text()}`)
  }
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { type, record, old_record } = await req.json()

    if (
      type !== 'UPDATE' ||
      record?.status !== 'car_assigned' ||
      !record?.assigned_car_id
    ) {
      return new Response('ignored', { status: 200, headers: corsHeaders })
    }

    if (
      old_record?.status === 'car_assigned' &&
      old_record?.assigned_car_id === record?.assigned_car_id
    ) {
      return new Response('ignored', { status: 200, headers: corsHeaders })
    }

    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const { data: car } = await adminClient
      .from('cars')
      .select('driver_user_id, number')
      .eq('id', record.assigned_car_id)
      .single()

    if (!car?.driver_user_id) {
      return new Response('no driver', { status: 200, headers: corsHeaders })
    }

    await adminClient.from('notifications').insert({
      user_id:    car.driver_user_id,
      request_id: record.id,
      type:       'mission_assigned',
      title:      'Nova missão atribuída',
      body:       `Carro ${car.number} designado para uma solicitação.`,
    })

    // FCM push — failure is logged but never surfaces as HTTP 500.
    try {
      const { data: profile } = await adminClient
        .from('profiles')
        .select('push_token')
        .eq('id', car.driver_user_id)
        .single()

      if (profile?.push_token) {
        const projectId   = Deno.env.get('FIREBASE_PROJECT_ID')!
        const clientEmail = Deno.env.get('FIREBASE_CLIENT_EMAIL')!
        // Secrets stored with literal \n must be unescaped back to real newlines.
        const privateKey  = Deno.env.get('FIREBASE_PRIVATE_KEY')!.replace(/\\n/g, '\n')

        const accessToken = await getFcmAccessToken(clientEmail, privateKey)
        await sendFcmPush({
          projectId,
          token:       profile.push_token,
          title:       'Nova missão atribuída',
          body:        `Carro ${car.number} designado para uma solicitação.`,
          data:        { request_id: record.id },
          accessToken,
        })
      }
    } catch (pushErr) {
      console.error('FCM push failed (non-fatal):', pushErr)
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

import { createClient } from '@supabase/supabase-js'
import { serverSupabaseServiceRole } from '#supabase/server'
import type { Database } from '~~/app/types/database.types'

const DELETE_ERRORS = ['company_has_members', 'company_name_mismatch']
const ATTACHMENTS_BUCKET = 'attachments'
const REMOVE_BATCH = 100

export default defineEventHandler(async (event) => {
  // The session is not in cookies, so the client sends its access token explicitly.
  const authorization = getHeader(event, 'authorization') ?? ''
  const accessToken = authorization.startsWith('Bearer ') ? authorization.slice('Bearer '.length).trim() : ''
  if (!accessToken) {
    throw createError({ statusCode: 401, statusMessage: 'not_authenticated' })
  }

  const { url, key } = useRuntimeConfig(event).public.supabase
  const client = createClient<Database>(url, key, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    global: { headers: { Authorization: `Bearer ${accessToken}` } },
  })
  const { data: claimsData } = await client.auth.getClaims(accessToken)
  const userId = claimsData?.claims.sub
  if (!userId) {
    throw createError({ statusCode: 401, statusMessage: 'not_authenticated' })
  }

  const body = await readBody(event)
  const companyName = typeof body?.companyName === 'string' ? body.companyName : ''

  // The rows disappear with the company, so the file paths are read before it is deleted.
  const { data: files } = await client.from('attachments').select('storage_path')
  const paths = (files ?? []).map(file => file.storage_path)

  // Runs as the caller: the database decides between leaving a company and deleting it.
  const { data: outcome, error } = await client.rpc('delete_account_data', { p_company_name: companyName })
  if (error) {
    const isKnown = DELETE_ERRORS.includes(error.message)
    throw createError({ statusCode: isKnown ? 400 : 500, statusMessage: isKnown ? error.message : 'delete_failed' })
  }

  const admin = serverSupabaseServiceRole(event)
  if (outcome === 'company_deleted') {
    for (let start = 0; start < paths.length; start += REMOVE_BATCH) {
      const { error: removeError } = await admin.storage.from(ATTACHMENTS_BUCKET).remove(paths.slice(start, start + REMOVE_BATCH))
      if (removeError) {
        console.error('Removing files of a deleted company failed', removeError.message)
      }
    }
  }

  // Records of a company that stays name their author, so such a sign-in is emptied instead of removed.
  const { error: deleteError } = await admin.auth.admin.deleteUser(userId)
  if (deleteError) {
    const { error: softError } = await admin.auth.admin.deleteUser(userId, true)
    if (softError) {
      console.error('Deleting a user failed', softError.code)
      throw createError({ statusCode: 502, statusMessage: 'delete_failed' })
    }
  }

  return { outcome: outcome === 'company_deleted' ? ('company_deleted' as const) : ('left' as const) }
})

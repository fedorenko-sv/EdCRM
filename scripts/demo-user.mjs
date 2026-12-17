import {createClient} from '@supabase/supabase-js'
import {randomBytes} from 'node:crypto'
import {writeFileSync} from 'node:fs'
const url=process.env.NEXT_PUBLIC_SUPABASE_URL
if(url!=='http://127.0.0.1:58421') throw Error('Local demo only')
const db=createClient(url,process.env.SUPABASE_SECRET_KEY)
const email='demo@edcrm.example'
const password=randomBytes(24).toString('base64url')
const {error}=await db.auth.admin.createUser({email,password,email_confirm:true})
if(error)throw error
writeFileSync(process.argv[2],email+'\n'+password+'\n',{flag:'wx',mode:0o600})

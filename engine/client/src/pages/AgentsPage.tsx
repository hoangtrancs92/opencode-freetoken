import { useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { apiFetch } from '@/lib/api'
import { PageHeader } from '@/components/page-header'
import { CopyButton } from '@/components/copy-button'
import { Button } from '@/components/ui/button'
import { useI18n } from '@/i18n'

export default function AgentsPage() {
  const { t } = useI18n()
  const [reveal, setReveal] = useState(false)
  const { data, isError } = useQuery<{ apiKey: string }>({
    queryKey: ['api-key'], queryFn: () => apiFetch('/api/settings/api-key'),
  })
  const origin = import.meta.env.DEV
    ? 'http://' + window.location.hostname + ':' + __SERVER_PORT__ : window.location.origin
  const config = 'BASE_URL=' + origin + '/v1\nAPI_KEY=' + (data?.apiKey ?? '<api-key>') + '\nMODEL=auto'
  const displayed = reveal ? config : config.replace(data?.apiKey ?? '<api-key>', '••••••••')
  return <div>
    <PageHeader title={t('agents.title')} description={t('agents.description')} />
    <section className="max-w-2xl rounded-3xl border bg-card p-6 space-y-4">
      <h2 className="font-semibold">Nova AI · OpenAI-compatible API</h2>
      {isError ? <p role="alert">{t('common.error')}</p> : <>
        <pre className="overflow-x-auto rounded-xl bg-muted p-4 text-sm">{displayed}</pre>
        <div className="flex gap-2">
          <Button variant="outline" onClick={() => setReveal(!reveal)}>{t(reveal ? 'common.hide' : 'common.show')}</Button>
          {data && <CopyButton text={config} label={t('common.copy')} />}
        </div>
      </>}
    </section>
  </div>
}

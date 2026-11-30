import { translate } from '@/i18n/i18n'
import type { LaravelProject } from '@/lib/lsp/laravel-project'
import type { LanguageServerId } from '../../../../shared/language-server-types'

const KEY = 'auto.components.settings.RepositoryLanguageServersSection'

export function phpLanguageServerHints(
  laravel: LaravelProject | null,
  choice: LanguageServerId | null
): string[] {
  if (!laravel) {
    return []
  }
  const hints: string[] = []
  if (choice !== 'intelephense') {
    // Why: measured on a Laravel 10 app, 35s against about 7 minutes for a first index.
    hints.push(
      translate(
        `${KEY}.laravelPrefersIntelephense`,
        'Laravel project: Intelephense indexes it much faster than Phpactor and needs no PHP on this machine.'
      )
    )
  }
  return hints
}

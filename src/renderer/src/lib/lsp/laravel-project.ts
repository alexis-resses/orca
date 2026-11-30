import { joinPath } from '@/lib/path'

export type LaravelProject = { rootPath: string }

const LARAVEL_REQUIREMENT = /"laravel\/framework"\s*:/

/** A Laravel app root: `artisan` next to a composer.json that requires laravel/framework. */
export async function detectLaravelProject(rootPath: string): Promise<LaravelProject | null> {
  const [composer, hasArtisan] = await Promise.all([
    window.api.fs.readFile({ filePath: joinPath(rootPath, 'composer.json') }).catch(() => null),
    window.api.fs.pathExists({ filePath: joinPath(rootPath, 'artisan') }).catch(() => false)
  ])
  if (!hasArtisan || !composer || composer.isBinary) {
    return null
  }
  return LARAVEL_REQUIREMENT.test(composer.content) ? { rootPath } : null
}

import { mkdir, readFile, writeFile } from 'node:fs/promises'
import path from 'node:path'

const frameworks = ['React', 'Vue', 'Svelte']

// Keep code opaque while processing the site's Markdown directives. Framework
// wrappers can span paragraphs and fenced examples as well as a few words.
export function frameworkMarkdown(
  source,
  framework,
  rewriteLinks = (text) => text,
) {
  const code = []
  const protectedSource = source.replace(
    /^( {0,3})(`{3,}|~{3,})[^\n]*\n[\s\S]*?^ {0,3}\2(?:`*|~*)[ \t]*$|(`+)[^\n]*?\3/gm,
    (literal) => '\0' + (code.push(literal) - 1) + '\0',
  )
  const filtered = protectedSource
    .replace(
      /^:::tabs key:(\S+)[ \t]*\n([\s\S]*?)^:::[ \t]*$/gm,
      (_, key, body) => {
        const tabs = [
          ...body.matchAll(/^== ([^\n]+)\n([\s\S]*?)(?=^== |(?![\s\S]))/gm),
        ]
        if (key === 'frameworks') {
          return (
            tabs.find((tab) => tab[1].trim() === framework)?.[2].trim() ?? ''
          )
        }
        return tabs
          .map(
            ([, label, content]) =>
              '**' + label.trim() + '**\n\n' + content.trim(),
          )
          .join('\n\n')
      },
    )
    .replace(/<(React|Vue|Svelte)>([\s\S]*?)<\/\1>/g, (_, name, body) =>
      name === framework ? body : '',
    )
    .replace(/<Opt v="([^"]+)">([\s\S]*?)<\/Opt>/g, (_, names, body) =>
      names.split('|').some((name) => name.trim().split(' ')[0] === framework)
        ? body
        : '',
    )
  return rewriteLinks(filtered).replace(/\0(\d+)\0/g, (_, n) => code[n])
}

export async function generateFrameworkDocs({ srcDir, outDir }) {
  const indexPath = path.join(outDir, 'llms.txt')
  const index = await readFile(indexPath, 'utf8')
  // Use the same inventory and order as the root documentation index.
  const entries = new Set(
    [...index.matchAll(/\]\(\/([^()#]+\.md)\)/g)].map((m) => m[1]),
  )
  const sources = new Map()
  for (const page of entries) {
    sources.set(page, await readFile(path.join(srcDir, page), 'utf8'))
  }

  const links = []
  for (const framework of frameworks) {
    const prefix = '/' + framework.toLowerCase()
    const dir = path.join(outDir, prefix)
    const scopedLinks = (text) =>
      text.replace(
        /\]\(\/([^\s)#]+)(#[^\s)]*)?\)/g,
        (original, target, anchor = '') => {
          const page = target.endsWith('.md') ? target : target + '.md'
          return entries.has(page)
            ? '](' + prefix + '/' + page + anchor + ')'
            : original
        },
      )
    const bundle = []
    for (const [page, source] of sources) {
      const content = frameworkMarkdown(
        source.replace(/^---\n[\s\S]*?\n---\n/, ''),
        framework,
        scopedLinks,
      )
      const document =
        '---\nurl: ' + prefix + '/' + page + '\n---\n' + content.trim() + '\n'
      await mkdir(path.dirname(path.join(dir, page)), { recursive: true })
      await writeFile(path.join(dir, page), document)
      bundle.push(document)
    }
    await writeFile(
      path.join(dir, 'llms.txt'),
      scopedLinks(index).replace(
        '## Table of Contents',
        `[Full ${framework} reference](${prefix}/llms-full.txt)\n\n## Table of Contents`,
      ),
    )
    await writeFile(path.join(dir, 'llms-full.txt'), bundle.join('\n---\n\n'))
    links.push(
      `- ${framework}: [Index](${prefix}/llms.txt) · [Full reference](${prefix}/llms-full.txt)`,
    )
  }
  const navigation = '## Framework editions\n\n' + links.join('\n') + '\n'
  await writeFile(
    indexPath,
    index.replace(
      '## Table of Contents',
      navigation + '\n## Table of Contents',
    ),
  )
  const fullPath = path.join(outDir, 'llms-full.txt')
  await writeFile(
    fullPath,
    navigation + '\n' + (await readFile(fullPath, 'utf8')),
  )
}

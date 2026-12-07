import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import test from 'node:test'

const dist = new URL('../.vitepress/dist/', import.meta.url)
const read = (file) => readFile(new URL(file, dist), 'utf8')
const editions = [
  ['react', 'react', 'an `onChange` handler'],
  ['vue', 'vue3', '`v-model`'],
  ['svelte', 'svelte', '`bind:`'],
]

for (const [edition, adapter, binding] of editions) {
  test(edition + ' Markdown exports', async () => {
    const index = await read(edition + '/llms.txt')
    const full = await read(edition + '/llms-full.txt')
    const forms = await read(edition + '/guide/forms.md')
    for (const root of ['llms.txt', 'llms-full.txt']) {
      const text = await read(root)
      assert.ok(text.includes('/' + edition + '/llms.txt'))
      assert.ok(text.includes('/' + edition + '/llms-full.txt'))
    }
    const rootPages = [
      ...(await read('llms.txt')).matchAll(/\]\(\/([^()#]+\.md)\)/g),
    ]
    assert.ok(rootPages.some(([, page]) => page === 'guide/forms.md'))
    for (const [, page] of rootPages) {
      const url = edition + '/' + page
      assert.ok(index.includes('(/' + url + ')'), url)
      assert.ok(full.includes(await read(url)), url)
    }
    assert.ok(forms.includes('no need to attach ' + binding))
    assert.equal(
      forms.includes('and a `defaultValue` (if applicable)'),
      edition !== 'vue',
    )
    assert.deepEqual(
      [...new Set(forms.match(/@inertiajs\/(?:react|vue3|svelte)/g))],
      ['@inertiajs/' + adapter],
    )
    assert.ok(forms.includes('**Tailwind 4**') && forms.includes('**CSS**'))
    assert.match(forms, /`{3}ruby/)
    assert.doesNotMatch(forms, /:::tabs|<(?:React|Vue|Svelte|Opt)[ >]/)
  })
}

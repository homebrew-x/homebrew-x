export default {
  '*.{js,mjs,cjs,json,jsonc,md,mdx,yaml,yml}': ['eslint --fix', 'prettier --write'],
  '*.{ini,properties,pug,rb}': 'prettier --write',
  '.!(browserslist|nvm|yarn)rc': 'prettier --write',
}

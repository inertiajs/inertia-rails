# Integrating `shadcn/ui`

This guide demonstrates how to integrate [shadcn/ui](https://ui.shadcn.com) - a collection of reusable React components - with your Inertia Rails application.

## Getting Started in 5 Minutes

If you're starting fresh, create a new Rails application with Inertia (or skip this step if you already have one):

:::tabs key:languages

== TypeScript

```bash
rails new -JA shadcn-inertia-rails
cd shadcn-inertia-rails

bundle add inertia_rails

rails generate inertia:install --framework=react --typescript --vite --tailwind --no-interactive
Installing Inertia's Rails adapter
...
```

== JavaScript

```bash
rails new -JA shadcn-inertia-rails
cd shadcn-inertia-rails

bundle add inertia_rails

rails generate inertia:install --framework=react --vite --tailwind --no-interactive
Installing Inertia's Rails adapter
...
```

:::

> [!NOTE]
> You can also run `rails generate inertia:install` to run the installer interactively.
> Need more details on the initial setup? Check out our [server-side setup guide](/guide/server-side-setup.md).

## Setting Up Path Aliases

The generator already maps `@/*` to `app/frontend` for Vite (through `vite-plugin-ruby`) and, with TypeScript, in `tsconfig.app.json`. The `shadcn` CLI reads aliases from the root config file only, so add the same mapping there.

:::tabs key:languages

== TypeScript

Add `compilerOptions` to your `tsconfig.json`:

```json lines
{
  "files": [],
  "references": [
    // ...
  ],
  "compilerOptions": {
    "paths": {
      "@/*": ["./app/frontend/*"]
    }
  }
}
```

== JavaScript

Create a `jsconfig.json`:

```json
{
  "compilerOptions": {
    "paths": {
      "@/*": ["./app/frontend/*"]
    }
  }
}
```

:::

> [!WARNING]
> Without this mapping, the CLI writes files such as `lib/utils` into a literal `@/` directory in the project root.

## Initializing `shadcn/ui`

The generator sets up Tailwind CSS v4 with the `@tailwindcss/vite` plugin and no `tailwind.config.js`; the `shadcn` CLI detects it as v4. Initialize `shadcn/ui`:

```bash
npx shadcn@latest init

✔ Preflight checks.
✔ Verifying framework. Found Vite.
✔ Validating Tailwind CSS. Found v4.
✔ Validating import alias.
✔ Which preset would you like to use? › Nova
✔ Writing components.json.
✔ Checking registry.
✔ Installing dependencies.
✔ Created 1 file:
  - app/frontend/lib/utils.ts
✔ Updating app/frontend/entrypoints/application.css

Project initialization completed.
You may now add components.
```

The CLI adds the theme to `application.css`: `@import "tw-animate-css"`, a `dark` variant, `@theme inline` and the `:root` and `.dark` color variables. In `components.json`, `tailwind.config` stays empty, as Tailwind CSS v4 needs no JavaScript config.

You're all set! Want to try it out? Add your first component:

```shell
npx shadcn@latest add button
```

Now you can import and use your new button component from `@/components/ui/button`. Happy coding!

> [!NOTE]
> Check out the [`shadcn/ui` components gallery](https://ui.shadcn.com/docs/components/accordion) to explore all the beautiful components at your disposal.

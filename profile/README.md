# Nubit Labs

We build, deploy and operate software for companies in Peru: our own SaaS products, custom systems, and the managed infrastructure they run on.

**[nubit.io](https://nubit.io)** · Arequipa, Peru · [contacto@nubit.pe](mailto:contacto@nubit.pe)

## Products

| Product | What it does |
| --- | --- |
| **[Nubit ERP](https://erp.nubit.pe)** | Web point of sale with SUNAT electronic invoicing, inventory, purchases and cash control, for pharmacies, restaurants, hardware stores and retail |
| **[Illari](https://illari.pe)** | Management for early-stimulation centers: scheduling, sessions, development assessments, payments, and a portal for families |
| **[Nubit Inbox](https://inbox.nubit.pe)** | WhatsApp and webchat in one inbox, with an AI assistant that answers customers and hands off to your team |

We also do custom software, managed hosting, AI automation and mobile apps. See [nubit.io](https://nubit.io).

## Open source

### Nubit stack: an admin system from annotated entities

Symfony + API Platform on the backend, React on the frontend. Annotate an entity and get a working CRUD screen, with multi-tenancy, workflows and document sequences available as bundles.

| Repository | What it is |
| --- | --- |
| **[nubit-skeleton](https://github.com/nubitio/nubit-skeleton)** | Template repository to start from: Symfony 7.4, API Platform 4, PHP 8.4 and `@nubitio/react-admin` |
| **[nubit-symfony](https://github.com/nubitio/nubit-symfony)** | Backend packages, published on [Packagist](https://packagist.org/packages/nubitio/): `platform`, `api-platform`, `admin-bundle`, `tenant-bundle`, `workflow-bundle`, `sequence-bundle` |
| **[nubit-react](https://github.com/nubitio/nubit-react)** | Nine `@nubitio/*` packages on [npm](https://www.npmjs.com/package/@nubitio/react-admin) for API Platform / Hydra and REST backends: CRUD engine, admin shell, UI kit, dashboards |

```bash
gh repo create my-app --template nubitio/nubit-skeleton --private --clone
```

The split repositories (`platform`, `api-platform`, `admin-bundle`, `tenant-bundle`, `workflow-bundle`, `sequence-bundle`) are read-only mirrors for Composer. Open issues and pull requests on `nubit-symfony` or `nubit-react`.

### Infrastructure tools

| Repository | What it is |
| --- | --- |
| **[nubit-agent](https://github.com/nubitio/nubit-agent)** | Go agent that runs on our hosting servers and carries out provisioning tasks |
| **[nubit-hosting-panel](https://github.com/nubitio/nubit-hosting-panel)** | `hostingctl`, a Rust CLI/TUI to operate hosting clients, Caddy sites and databases |
| **[nubit-erp-hardware-agent](https://github.com/nubitio/nubit-erp-hardware-agent)** | Rust agent that connects the Nubit ERP web POS to thermal printers and RS-232 scales |

## Contributing and security

- **Bugs and questions** about a public package: open an issue on its repository. Start with [CONTRIBUTING.md](https://github.com/nubitio/.github/blob/main/CONTRIBUTING.md).
- **Vulnerabilities**: report them privately from the **Security** tab of the affected repository, never in a public issue. Details in [SECURITY.md](https://github.com/nubitio/.github/blob/main/SECURITY.md).
- Shared issue templates, community files and reusable GitHub Actions live in [`.github`](https://github.com/nubitio/.github).

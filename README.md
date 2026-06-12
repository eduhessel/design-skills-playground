# design-skills-playground

Coleção de **Agent Skills** de design/UI para o Cursor, com fontes em `skills/` e instalação automática em `.cursor/skills/` (projeto) e `~/.cursor/skills/` (global).

## Skills instaladas (11)

| Skill | Quando usar |
|-------|-------------|
| `frontend-design` | UI nova com identidade visual forte e anti-template |
| `design-taste-frontend` | Landing pages, portfolios e redesigns anti-slop |
| `ui-ux-pro-max` | Inteligência UX/UI com busca em banco de dados (estilos, cores, tipografia, stacks) |
| `web-design-guidelines` | Revisão de UI contra Web Interface Guidelines (acessibilidade, UX) |
| `shadcn-ui` | Integração, instalação e customização de componentes shadcn/ui |
| `ui-styling` | shadcn/ui + Tailwind + designs em canvas |
| `design-system` | Tokens, especificações de componentes, slides estratégicos |
| `design` | Logo, CIP, banners, ícones, social photos |
| `brand` | Voz de marca, identidade visual, consistência |
| `slides` | Apresentações HTML com Chart.js e design tokens |
| `banner-design` | Banners para redes sociais, ads e heroes |

## Instalação / reinstalação

```powershell
# Na raiz do repositório
.\scripts\install-skills.ps1

# Só projeto ou só global
.\scripts\install-skills.ps1 -ProjectOnly
.\scripts\install-skills.ps1 -GlobalOnly

# Sobrescrever skills existentes
.\scripts\install-skills.ps1 -Force
```

O script também:
- Corrige nomes `ckm:*` do pacote ui-ux-pro-max para o formato do Cursor
- Adiciona frontmatter em `ui-ux-pro-max` (gerado pelo `uipro init`)
- Ajusta comandos `python` para Windows
- Cria junction `skills/ui-ux-pro-max` → `.cursor/skills/ui-ux-pro-max`

### Pré-requisitos

- **Cursor** com suporte a Agent Skills
- **Python 3.x** para `ui-ux-pro-max` (scripts de busca). No Windows use o launcher `py` (já configurado nos SKILL.md instalados)
- **uipro-cli** (opcional, para atualizar só ui-ux-pro-max):
  ```powershell
  npm install -g uipro-cli
  uipro init --ai cursor --force
  ```

## Como usar no Cursor

1. Reinicie o Cursor após instalar
2. Invoque com `@nome-da-skill` no chat, por exemplo:
   - `@frontend-design Crie uma landing page para um app de finanças`
   - `@ui-ux-pro-max Planeje o design system de um dashboard SaaS`
   - `@web-design-guidelines Revise a acessibilidade desta página`
   - `@shadcn-ui Adicione um data table com filtros`

Skills também aparecem em **Settings → Rules → Agent Skills**.

## Estrutura do repositório

```
skills/                          # Fontes canônicas
├── frontend-design/
├── design-taste-frontend/
├── shadcn-ui/
├── web-design-guidelines/
├── ui-ux-pro-max-skills/        # Repo vendor (não editar direto)
└── _vendor/skills-cli/          # CLI npx skills (referência)

.cursor/skills/                  # Instalação no projeto (Cursor)
scripts/install-skills.ps1       # Script de sincronização
```

## Roteamento sugerido

| Tarefa | Skill |
|--------|-------|
| UI com personalidade forte | `frontend-design` ou `design-taste-frontend` |
| Landing / dashboard com dados UX | `ui-ux-pro-max` |
| Componentes shadcn/Tailwind | `ui-styling` ou `shadcn-ui` |
| Tokens e design system | `design-system` |
| Slides HTML | `slides` |
| Brand / logo / banner | `design`, `brand`, `banner-design` |
| Auditoria de acessibilidade web | `web-design-guidelines` |

## Verificação

Após instalar, valide `ui-ux-pro-max` (requer Python):

```powershell
py .cursor/skills/ui-ux-pro-max/scripts/search.py "saas dashboard" --design-system -p "Test"
```

Ou execute o instalador, que valida os 11 `SKILL.md` automaticamente.

## Notas

- Skills globais existentes como `nova-pagina` **não são removidas** pelo script (a menos que use `-Force` no mesmo nome)
- `design-taste-frontend` é extensa (~1300 linhas); invoque só quando precisar de direção visual profunda
- Para atualizar `shadcn-ui` ou `web-design-guidelines` das fontes upstream:
  ```powershell
  npx skills add vercel-labs/agent-skills --skill web-design-guidelines --copy -y
  npx skills add google-labs-code/stitch-skills --skill shadcn-ui --copy -y
  ```
  Depois copie de `.agents/skills/` para `skills/` e rode `.\scripts\install-skills.ps1 -Force`

# Marca Cuidado Digital: arquivos-mestre

Matrizes em alta resolução, escolhidas do pacote "Logo Nova 2026" para as personalizações desta instalação.
Esta pasta **não é servida** pelo Chatwoot: gere a partir daqui as versões web em `public/brand-assets/cuidado/`.

Cores da marca (veja `DESIGN_SYSTEM.md` na raiz do projeto de deploy): laranja `#FF7A00`, navy `#060C29`, títulos `#262F65`.

| Arquivo | Tamanho | Fundo | Uso |
|---|---|---|---|
| `simbolo-cd.png` | 1639×785 | transparente, claro e escuro | Símbolo "CD" isolado: avatares, selos, espaços estreitos. Origem: "Logotipo CD Laranja Metálico". |
| `logotipo-horizontal-claro.png` | 2125×715 | **só fundo claro** | Logo principal no tema claro (topbar, login, `LOGO`). **Derivado**: é o horizontal oficial com o texto prateado recolorido em navy (`#060C29`→`#333F85`); símbolo e "Provider" intactos. Troque pela versão oficial se o designer entregar uma. |
| `logotipo-horizontal-escuro.png` | 2125×715 | **só fundo escuro** | Logo principal no tema escuro e sobre navy (topbar, login, `LOGO_DARK`, cabeçalho de e-mail). Texto prateado: some em fundo claro. Origem: "Logotipo Cuidado Digital transparente". |
| `logotipo-vertical-claro.png` | 1117×652 | **só fundo claro** | Versão empilhada para áreas quadradas em fundo claro (página de login, capas, impressos). Origem: "Logo Cuidado Digital e Tech em azul-marinho". Tem franja laranja nas bordas: não use abaixo de ~120 px de largura. |
| `logotipo-vertical-escuro.png` | 819×445 | **só fundo escuro** | Versão empilhada sobre navy. Origem: "cd-transparente-1024". |
| `icone-transparente-2048.png` | 2048×2048 | transparente | Matriz de favicons e ícones de app (`favicon-*`, `apple-icon-*`, `android-icon-*`, `ms-icon-*`, `LOGO_THUMBNAIL`). |
| `icone-navy-2048.png` | 2048×2048 | navy sólido | Ícone de app com fundo próprio (instalação como PWA, lojas, Apple touch icon sem transparência). |

## Versões web em uso (`public/brand-assets/cuidado/`)

| Arquivo | Origem | Onde aparece |
|---|---|---|
| `logo-horizontal-claro.png` (380×128) | `logotipo-horizontal-claro.png` | Configuração `LOGO`: topbar e login no tema claro |
| `logo-horizontal-escuro.png` (380×128) | `logotipo-horizontal-escuro.png` | Configuração `LOGO_DARK`: topbar e login no tema escuro |
| `logo-thumbnail.png` (512×512) | `icone-transparente-2048.png` | Configuração `LOGO_THUMBNAIL`: sidebar, widget |
| `email-logo.png` (140×64) | símbolo CD | Cabeçalho navy dos e-mails (`app/views/layouts/mailer/base.liquid`) |

Altura de 128 px deixa os logos nítidos até 4× nos tamanhos usados (`h-7`/`h-8`). Para gerar outra versão, use o ImageMagick da própria imagem:

```sh
docker run --rm --user 0 --entrypoint sh -v "$PWD":/repo cuidadodigital/chatwoot:<tag> -c \
  'magick /repo/brand/logotipo-horizontal-escuro.png -resize x128 -strip /repo/public/brand-assets/cuidado/logo-horizontal-escuro.png'
```

`LOGO`, `LOGO_DARK` e `LOGO_THUMBNAIL` ficam no banco (configurações da instalação), não no `installation_config.yml`.
O site passa pelo Cloudflare, que guarda arquivos estáticos em cache por até 1 ano: ao **substituir** uma imagem com o mesmo nome, faça purge dela no Cloudflare.

## Fora daqui (ficam no pacote original)

- Capas de redes sociais e WhatsApp, wallpaper 4K e a prancha promocional: material de divulgação, sem uso no Chatwoot.
- `Logotipo CD Laranja Brilhante`: variação do símbolo; o "Metálico" foi escolhido por ser o mesmo dos favicons.
- `Logo Cuidado Digital em tema claro`: tipografia diferente (não itálica) do resto da marca e franja laranja nas bordas.
- `cd-azul-profundo-*`: o vertical sobre navy sem transparência; `logotipo-vertical-escuro.png` cobre o mesmo uso em qualquer fundo escuro.
- Favicons prontos (`favicon-*`, `android-chrome-*`, `apple-touch-icon`, `favicon.ico`) e SVGs 48/64: os PNGs são iguais aos já publicados, e os SVGs só embutem um PNG de 64 px (não são vetoriais).

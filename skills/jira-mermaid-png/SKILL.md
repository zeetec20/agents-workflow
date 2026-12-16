---
name: jira-mermaid-png
description: "Use when a Jira ticket needs a diagram: render Mermaid to PNG with mmdc and embed it, because Jira cannot render mermaid fences."
---

# Jira diagrams: render Mermaid to PNG, never paste the fence

Jira Cloud has no Mermaid renderer. A ```mermaid fence is stored as an ADF `codeBlock` and displayed as source. Render locally, embed the image.

## Render

```bash
export PUPPETEER_EXECUTABLE_PATH="${PUPPETEER_EXECUTABLE_PATH:-$(command -v google-chrome-stable || command -v google-chrome || command -v chromium)}"
mkdir -p /tmp/jira-diagrams && cd /tmp/jira-diagrams
mmdc -i flow.mmd -o stop-<KEY>-<slug>.png -b white -w 900
```

- `mmdc` is installed via Nix (`mermaid-cli`). Without `PUPPETEER_EXECUTABLE_PATH`, `mmdc` fails with `Could not find Chrome (ver. …)`.
- Flags: `-b white` (Jira is light), `-w 900` (readable at 80% width), add `-s 2` only for tiny diagrams.
- **Line breaks: `<br/>`, never `\n`** — mermaid 11 keeps `\n` as literal text. Convert with `sed 's/\\n/<br\/>/g'`.
- Check: `file out.png` (plausible px, non-zero bytes). Emoji render fine via Apple Color Emoji / Noto Color Emoji; if one becomes a box, replace it with a word.

## Upload and embed

1. Phase 1: `executeWrite { name: "uploadAttachmentToJiraIssue", cloudId, inputs: { issueIdOrKey, filePath } }`, then run the returned `uploadCommand`; its JSON stdout carries the media id and collection.
2. Do NOT run phase 2 for that file — it would duplicate the image as a plain attachment.
3. Embed in the body via `editJiraIssue` with `contentFormat: "html"`:
   `<figure data-type="media-single" data-layout="center" data-width="80" data-width-type="percentage"><div data-type="media" data-media-type="file" data-id="ID" data-collection="COLLECTION" data-alt="name.png"></div><figcaption>Caption</figcaption></figure>`
4. `data-width-type="percentage"` is mandatory beside `data-width`, else Jira reads the number as pixels.
5. Always fetch the current body as HTML first and write the whole body back — a markdown write drops media. Keep the source in `<details><summary>Mermaid source</summary><pre><code class="language-mermaid">…</code></pre></details>` so the diagram is regenerable.
6. No layout sections in a Jira body (`<section data-type="layout-*">`) — refused, saves an empty description.

## Fallbacks

- No media id/collection obtainable: run phase 2 to plain-attach the PNG and put `<p>📎 name.png</p>` where the diagram belongs.
- `inlineFileId` + `inlineFileCollection` on `editJiraIssue` appends the image at the end of the body — only when position does not matter.

---
name: gemini-pictures
description: Use when a picture for the game has to be painted, repainted or edited in Gemini, one or a whole batch, or when the owner says "Gemini", "batch", "paint this" or "use my Chrome" in this repository. Read it before any other Gemini skill, also when Chrome seems to be missing.
---

# Gemini pictures for Floppy Tales

Claude paints by working the owner's own Chrome, where they are signed in to Gemini. That only works in a session that can reach their Chrome, so check that before anything else.

## 1. Can this session reach Chrome?

1. Search the tools for `claude-in-chrome`, then call `tabs_context_mcp` with `createIfEmpty: true`.
2. Go by what happened:

| What happened | What to do |
| --- | --- |
| It lists tabs | Chrome works. Go to step 2 |
| "Claude in Chrome requires permission" | The connection is fine. Ask the owner to approve the question on screen, for the whole session. A run without a window (`claude -p`) can't ask, so use a normal session |
| The tools are there, but no browser is connected | Ask the owner to open Chrome, with the Claude extension on and signed in to the same Claude account and organization. In a terminal, `/chrome` > Reconnect extension. Then try once more |
| There are no such tools, and this runs on the owner's computer | In a terminal: leave, and start again with `claude --chrome`, or double-click `tools/paint-with-gemini.cmd` on Windows. In the desktop app: turn on Claude in Chrome for the session |
| There are no such tools, and this runs in the cloud (`CLAUDE_CODE_REMOTE` is `true`) | This session can never reach it. Do the handover below |

### Handover from the cloud

Say in the first line that this is a cloud session and can't use their Chrome. Then give the owner these two ways, and a message to paste that holds the whole task:

- **On the laptop:** a new Code session in the Claude desktop app with **Local** chosen as the place it runs, before the first message, and the `floppy-defense` folder. Or `tools/paint-with-gemini.cmd`.
- **From any device:** a new thread in the Floppy Defense project, while the laptop is awake with Chrome open.

Push the batch file and references to a branch if they took work to make, and name the branch in the message to paste. The new session can't see this one's files.

End there. A card that starts another session opens it in the cloud again, so don't offer one. The paid Gemini API needs the owner's yes first: they have said no to it before.

## 2. Make the batch

If the account skill `gemini-batch-image-to-github` is available, follow it for the batch file, the hand-over to the Gemini Agent and the checks. Without it: write one markdown file in which every request is numbered and complete on its own, attach it with its references at https://gemini.google.com/agent , and send one message asking it to work through the whole file.

What this game adds:

- **The look** is in `docs/painted-art.md`, and names, looks and heights in `docs/game-lore-sheet.md`. A plan in `docs/plans/` may already hold the prompts. Put the style into every request.
- **References:** attach the character's own picture from `art/`, laid on the flat background colour. Characters drift without one.
- **Attaching files:** in a session on the owner's computer, use the browser's `file_upload` tool with the file's path (10 MB at most for one upload). In a project thread, put the files unconverted in a Google Drive folder, then in Gemini + > Add from Drive.
- **Downloading:** open each picture full size and use ... > Download there, with a real mouse click. The menu in the chat saves the first picture of the reply every time. If no file arrives, reload the page.
- **Maps and exact layouts** come out wrong. Ask for the pieces and put them together with a script.

## 3. Put them in the game

New work goes on a branch: the cut-out in `art/`, packed as `docs/painted-art.md` says. Show the owner the first picture of a new style beside the current one before making the rest. This repository is public, so keep the owner's name, account and folder paths out of it.

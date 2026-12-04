---
name: figma-to-tokens
description: Reads specs from the Figma file and turns them into design-system tokens and component metrics with the line heights Figma uses, then checks the result on the simulator. Use when implementing or updating UI from Figma, or when the app and Figma disagree.
---

# Figma to tokens

## 1. Read the design
- With the Figma MCP, call `create_session` with the file key, then:
  - `get_metadata` for the node tree and frames;
  - `get_design_context` for the code-level spec;
  - `get_variable_defs` for variables;
  - `get_screenshot` for a visual reference.
- If the MCP can't open the file (a view-only link from another team, for example), duplicate it into your drafts and read the copy. As a last resort, read node properties through the Plugin API in the browser. Delete the copy afterwards.
- Treat Figma output as a reference, never as code to paste: it uses absolute positions and raw values.

## 2. Map it to tokens (`Packages/DesignSystem/Sources/DesignSystem/Tokens`)
| Figma | Token |
|---|---|
| Fills and strokes | `DSColor`: a semantic name, a light value 1:1 from Figma, a dark value from the iOS system palette, and a doc comment naming the layer and hex |
| Gaps and paddings | `DSSpacing`, on the existing scale |
| Corner radii | `DSRadius` |
| Fixed sizes (buttons, icons, cards) | `DSSize` |
| Text | `DSTextStyle` in `DSTypography.swift`: an Apple text style (for Dynamic Type) plus Figma's size, weight and line height |
| Icons | `Icons.xcassets` plus a `DSIcon` case, rendered as a template and hidden from VoiceOver when decorative |

## 3. Line heights
- SwiftUI draws text at the font's natural line height, and Figma's is taller.
- `DSTextStyle` adds `extra = scaled Figma line height − font line height` as line spacing, plus `extra / 2` of vertical padding, so each line box matches Figma and still scales with Dynamic Type.
- Add every new style to `figmaLineHeights` in `DesignSystemTests`.

## 4. Layout
- Rebuild Figma's absolute positions as stacks and spacing tokens.
- Pin chrome to the safe area, not to Figma's status-bar offset.

## 5. Inconsistencies
When Figma contradicts itself or the data, follow the data and record the decision in the README under *Assumptions*. Example: "Save 30%" next to prices that give 27%.

## 6. Verify
1. Run the app on a 390 pt wide simulator (iPhone 16e), the same width as the Figma frame.
2. Read frames with argent's `describe`. Coordinates are normalised, so multiply by 390 and 844.
3. Compare them with Figma's node frames. Aim for differences of 1 pt or less.

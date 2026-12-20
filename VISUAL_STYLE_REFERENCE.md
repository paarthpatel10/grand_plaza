# GRAND PLAZA: MALL TYCOON
# Visual Style Reference

**Version:** 1.0  
**Status:** Approved visual reference  
**Purpose:** Long-term visual direction for game development  
**Priority:** Reference only — gameplay development takes priority.

---

## 1. Purpose of This Document

This document defines the intended visual identity of Grand Plaza: Mall Tycoon.

The game is currently in its core development stage. The priority is implementing gameplay systems, simulation logic, construction, customer behaviour, economy and progression.

Full-scale art production will happen later.

Until then, this document serves as the visual reference for the coding agent whenever it:

- Creates temporary visual assets.
- Implements storefronts or building components.
- Designs placeholder characters.
- Creates UI layouts.
- Assembles mall environments.
- Makes visual decisions during gameplay development.

The goal is to maintain a consistent visual direction without slowing down core development.

**Important:** Do not attempt to implement the complete final art style during early gameplay development.

---

# 2. Primary Visual Reference

The approved Grand Plaza visual mockup is the primary reference for the intended appearance of the game.

It establishes the desired combination of:

- Nostalgic pixel-art presentation.
- Modern shopping mall architecture.
- Warm and colourful environments.
- Detailed storefronts.
- Small expressive characters.
- Rich environmental decoration.
- Clean and understandable management UI.

### Reference image

Recommended repository location:

`docs/references/grand_plaza_visual_reference.png`

Keep the generated Grand Plaza visual mockup at this location so it can be inspected alongside this document.

The reference image represents the desired visual destination, not a requirement to reproduce every element immediately.

---

# 3. Overall Art Direction

## 3.1 Style

**Modern nostalgic pixel art with detailed but readable environments.**

The visual direction should combine:

- The classic mall-management atmosphere of Shop Empire 2.
- The richer pixel-art environment and room details of Skyscraper Simulator.
- The architectural clarity and modular building presentation of Project Highrise.

Grand Plaza should have its own identity rather than copying the artwork of these games.

## 3.2 Visual Personality

The game should feel:

- Welcoming.
- Colourful.
- Playful.
- Nostalgic.
- Lively.
- Modern.
- Slightly whimsical.
- Suitable for a management and simulation game.

The mall should feel like a real shopping destination with its own personality.

---

# 4. Camera and Environment

## 4.1 Camera

- 2D side-view perspective.
- Side-on building cross-section.
- Multiple horizontally aligned floors.
- Visible shop interiors.
- Clear floor separation.
- Characters visible walking through corridors.
- No isometric perspective.

The player should be able to observe the entire mall as a building and understand how its individual floors connect.

## 4.2 Architecture

The intended architecture is a modern indoor shopping mall.

Visual characteristics:

- Wide shopping corridors.
- Glass storefronts.
- Large floor slabs.
- Structural columns.
- Modern ceilings.
- Railings.
- Escalators.
- Elevators.
- Indoor plants.
- Seating areas.
- Decorative lighting.
- Signboards and advertisements.

The mall should look like one connected architectural structure.

---

# 5. Storefront Design

Storefronts are one of the most important visual elements in Grand Plaza.

Avoid representing finished shops as simple coloured rectangles.

The intended final style should include:

- Distinctive signboards.
- Glass display windows.
- Visible entrances.
- Recognisable interiors.
- Furniture.
- Merchandise.
- Category-specific decorations.
- Individual lighting and colour accents.

Different businesses should be visually recognisable without reading their names.

### Example shop identities

**Clothing store**
- Clothing racks.
- Mannequins.
- Colourful displays.
- Fashion signage.

**Café**
- Coffee counter.
- Tables and chairs.
- Warm lighting.
- Menu boards.

**Electronics store**
- Display screens.
- Product shelves.
- Modern signage.
- Cooler accent colours.

These examples establish the desired level of visual differentiation.

---

# 6. Colour Palette

The overall palette should be warm and colourful.

Architecture should primarily use warm neutral colours, while storefronts and decorations provide stronger accents.

### Architectural colours

| Purpose | Hex |
|---|---|
| Warm ivory | #F1E6D2 |
| Light beige | #D8C6A9 |
| Warm brown | #78563E |
| Sandstone | #C8B99D |
| Dark brown | #594537 |
| Muted sky blue | #8FC7D8 |
| Pale blue | #D2F0F0 |
| Cool grey | #8D9697 |
| Warm yellow | #FFD78A |
| Leaf green | #6C9B61 |

### Accent colours

| Purpose | Hex |
|---|---|
| Coral | #E77C68 |
| Mustard | #E5B34E |
| Teal | #4F9E9B |
| Sky blue | #6FAAD0 |
| Lavender | #A68BC4 |
| Rose | #D989A6 |
| Dark navy | #394C64 |

These colours are references rather than strict limitations.

Avoid making the entire mall overly saturated.

---

# 7. Characters

Characters should be small, expressive pixel-art people.

The intended appearance:

- Recognisable silhouettes.
- Different clothing styles.
- Different hairstyles and accessories.
- Simple expressive faces.
- Side-facing movement.
- Consistent proportions.

Character categories will eventually include:

- Regular customers.
- Young shoppers.
- Families.
- Business professionals.
- Shop employees.
- Security guards.
- Cleaning staff.
- Maintenance workers.

The mall should eventually feel active even when the player is not interacting with it.

---

# 8. Environmental Detail

The final visual style should contain enough detail to make the environment feel alive.

Examples:

- Plants.
- Benches.
- Trash bins.
- Vending machines.
- Posters.
- Direction signs.
- Wall decorations.
- Ceiling lights.
- Product displays.
- Small decorative objects.

Use environmental detail carefully.

The objective is to create a rich environment without making gameplay information difficult to read.

---

# 9. Lighting and Shading

Use warm indoor lighting.

The intended visual treatment includes:

- Subtle shadows.
- Warm ceiling lights.
- Window highlights.
- Controlled contrast.
- Pixel-based shading.
- Small highlights on glass and metal.

Avoid excessive bloom, blur, photorealistic lighting or smooth gradients that conflict with the pixel-art presentation.

---

# 10. UI Direction

The management interface should be clean and easy to understand.

The approved direction is:

- Modern management panels.
- Warm neutral backgrounds.
- Colourful category icons.
- Clear typography.
- Consistent spacing.
- Recognisable construction buttons.
- Visible financial information.
- Clear selected, disabled and locked states.

The UI can be more modern than the game environment, but it should complement the pixel-art world.

The reference mockup provides an example of the desired overall balance.

---

# 11. Technical Visual Guidelines

These are preliminary guidelines for eventual art production.

- Use consistent pixel density.
- Prefer crisp pixel rendering.
- Use nearest-neighbour filtering for pixel-art textures.
- Prefer integer scaling.
- Avoid mixing unrelated art styles.
- Keep sprite dimensions consistent within asset families.
- Keep character proportions consistent.
- Use reusable storefront and architecture components.

An exact sprite size, tile size and animation standard will be finalised during the dedicated art-production phase.

Do not force these dimensions into the project before testing them against the actual game camera and construction grid.

---

# 12. Development Priority

This section is especially important.

Grand Plaza is currently prioritising core gameplay over final artwork.

## Current development priorities

1. Construction and building placement.
2. Multiple floors and building expansion.
3. Customer movement and navigation.
4. Shop interactions and purchases.
5. Revenue and expense simulation.
6. Employee systems.
7. Progression and unlocks.
8. Save/load functionality.

Visual development should support these systems without becoming a blocker.

## Temporary asset guidelines

During core development:

- Use simple placeholder sprites where necessary.
- Maintain approximate proportions based on the reference image.
- Use a consistent temporary colour palette.
- Keep placeholder storefronts visually distinguishable.
- Avoid spending excessive time polishing individual sprites.
- Do not build a large final asset library.
- Keep visual components replaceable.

The underlying game architecture should allow placeholder artwork to be replaced with final artwork later without rewriting gameplay systems.

---

# 13. Coding Agent Instructions

Whenever you work on visual elements in Grand Plaza, refer to this document and the approved reference image.

### Required behaviour

1. Preserve the side-view mall perspective.
2. Follow the warm and colourful visual direction.
3. Keep the modern shopping mall architectural identity.
4. Use small, expressive character proportions as the eventual target.
5. Prefer detailed but readable environments.
6. Maintain consistency between visual elements.
7. Keep visual systems modular and replaceable.

### During core development

- Prioritise functionality over artwork.
- Do not generate large numbers of final sprites.
- Do not delay gameplay implementation for visual polishing.
- Use placeholders when necessary.
- Avoid introducing a different visual direction.
- Do not unnecessarily refactor the rendering system.

### When creating mockups

The approved reference image should be the primary visual guide.

Do not interpret the reference as requiring an exact reproduction.

Use it to guide composition, proportions, palette, architectural appearance and overall atmosphere.

### Before major visual changes

If a proposed change significantly alters the established visual direction, explain the reason and obtain approval before proceeding.

---

# 14. Final Visual Identity

Grand Plaza: Mall Tycoon should eventually look like a polished modern nostalgic pixel-art mall simulation.

A colourful, detailed and lively shopping centre with modern architecture, expressive characters, distinctive businesses and a recognisable visual identity.

The visual experience should capture the charm of classic mall-management games while feeling like a fresh modern indie title.

**Visual direction: Approved.**

**Current priority: Build the game first. Polish the art later.**

**BUILD IT. MANAGE IT. EXPAND IT. MAKE IT AN EMPIRE.**
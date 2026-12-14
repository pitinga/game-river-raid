# Controls

control_layout.gd owns measured P02 geometry and pure hit testing; controls_renderer.gd draws panel art and feedback from explicit input state. screen.gd remains the event adapter and session coordinator. Do not change touch semantics, safe-area policy or P02 geometry in structural refactors; responsive redesign is M3.

Shared panel extents and mirror offsets come from `../p02_layout.gd`; measured control artwork anchors remain local. M3 handles adaptive layout/InputMap.

Ciclo 9: `game_screen.gd` centraliza entrada/layout P02, compartilhados por cena clássica principal e cena de regressão histórica. Não depende do modelo.

M3 production shell: adaptive_layout.gd, adaptive_renderer.gd and adaptive_game_screen.gd. Historical P02 shell remains unchanged for characterization. Shared normalized geometry; no domain dependency.

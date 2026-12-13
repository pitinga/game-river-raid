# Controls

control_layout.gd owns measured P02 geometry and pure hit testing; controls_renderer.gd draws panel art and feedback from explicit input state. screen.gd remains the event adapter and session coordinator. Do not change touch semantics, safe-area policy or P02 geometry in structural refactors; responsive redesign is M3.

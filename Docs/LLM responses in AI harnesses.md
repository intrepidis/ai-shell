# LLM responses in AI harnesses

I was happy with the responses from GPT 5.6 Sol, Opus 4.6 to 5, and Gemini 3.5; but since GPT 6.1 Sol, Opus 5.5, and Gemini 4 Argon I've found their responses to be harder to read. It tends to be due to it using words that make sense in it's thinking context, which I haven't been privy to (without reading back through all the chain of thought).

AI harness system prompts:
- ~/.claude/CLAUDE.md
- ~/.copilot/copilot-instructions.md

---

You've pinpointed one of the biggest friction points with the latest generation of reasoning models.

What you're experiencing is often called **"hidden premise bleed"** or **"thinking-token leakage."** Modern reasoning engines process complex chains of thought before generating their final user-facing text. When these models finalize their output, they frequently leak hyper-specific terminology, shorthand, or internal structural scaffolding that only made sense inside their hidden reasoning context.

The output ends up feeling overly dense, ungrounded, or full of unintroduced concepts—as if you walked into the middle of a conversation the model was having with itself.

---

### How to Fix This in Your System Prompts & Custom Instructions

You can force the model to strip out its internal workspace jargon and reset its communication frame before writing the final response.

Here are three effective prompt interventions you can append to your custom instructions, system prompts, or individual queries:

#### 1. The "Ground & Translate" Rule (Best General Fix)

> **Add to system prompt / custom instructions:**
> *"Before outputting your final response, assume I have not seen your internal chain of thought. Define or avoid any specialized terms, acronyms, or analytical shorthand that originated during your reasoning phase. Match the tone and readability of standard, accessible prose without skipping essential details."*

#### 2. Explicit Structural Separator

> **Add to custom instructions:**
> *"Treat your hidden reasoning as a draft workspace. Your final output must be a fully self-contained, stand-alone document that introduces all concepts, constraints, and terms cleanly from scratch."*

#### 3. Tone & Complexity Anchor

> **Add to individual prompts:**
> *"Explain this clearly for a human reader. Avoid internal reasoning jargon, ultra-compressed phrasing, or unintroduced shorthand. Output only clean, direct prose."*

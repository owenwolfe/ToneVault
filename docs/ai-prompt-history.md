# Starting Out
In CSCI 430, I learned how to use AI to plan, build, and test a project. For ToneVault, I used the Codex skill from class to scope the project and set up a simple codebase I could build on. As development progressed, I used AI to help plan the first features, debug issues, and test.

# Starting Out
Codex was also used throughout the project to assist with documentation, since it is far less likely to forget to add something in such as large project.

# Selected ToneVault prompts

I wanted ToneVault to help guitarists save settings they could recreate later, then give them useful starting points they could adapt to their own equipment. These selected prompts show how I scoped the early save flow, specified starter tones and templates, and asked about testing. I used Codex for planning, implementation, and testing guidance.

## Scope the first save flow

I gave Codex my ideas for the project, then asked for advice on what I should try to implement in time for the next progress update. Codex suggested connecting the Create Tone form to an in memory library so users could save a tone and open its details. That gave the milestone a concrete demo before Firestore was introduced.

## Give every account a starter library

> “For this update, I want to implement a starter tone library that gives every user a collection of basic guitar tones to work from rather than requiring them to create every tone from scratch.”

I proposed eight presets, including Classic Clean, Blues Overdrive, and Heavy Metal Rhythm. I specified realistic guitar, pickup, amp, and pedal settings, plus notes on when to use each sound. I also specified the account behavior. New and existing accounts should receive the presets once, setup should be safe to retry, and deleted presets should stay deleted. 

## Let users build on any saved tone

> “I want users to be able to use these starter tones as a foundation for creating their own sounds.”

I asked for a **Use as Template** action that prefills the existing Create Tone form from either a starter or a custom tone. I specified that saving should create a separate tone and that photos and recordings should stay with the source. I also asked for starter and custom filters and for presets to work with the existing search and Tone Recreation views. [Starter library and templates pull request](https://github.com/owenwolfe/ToneVault/pull/7)



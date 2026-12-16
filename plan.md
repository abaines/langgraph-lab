# Plan

The goal is one AI chat that several people share.
Anyone can type, and everyone sees every message and every answer,
so nobody has to copy messages back and forth between a friend and a chatbot.

Items are in order, and each is about one pull request.
Delete an item in the change that finishes it, or in the next one.
What's left here is what's left to do, and git history keeps the rest.

## Next

### Give ELIZA, the graph and the terminal a file each

The graph should know only "text in, reply out", so that another bot can take ELIZA's place.

### Read the keyboard in a node

One node reads what a person types, and another replies.
A conditional edge ends the chat on `quit`, so the loop lives in the graph.

### Show the chat on a web page

One page and one room, with the same graph behind it.
The graph now waits for a person with LangGraph's `interrupt`, because `input()` knows only one keyboard.
It runs in a container, and only the computer it runs on can open the page.

### Share the room between browsers

Each browser gets a random guest ID, and everyone sees new messages as they arrive.
When two people type at once, the bot takes the messages in order.

### Put a name on every message

Guests pick a display name.
It goes in the message's `name` field, so the bot can tell who said what.

### Answer with a real model

It takes ELIZA's place behind the same "text in, reply out".
The tests keep using a fake one.
[Choosing a model](choosing-a-model.md) has the candidates.

## Before other computers can open it

### Home network

Choose the computer that runs the container, and ask for a shared access code.

### A demo in the cloud

It's the same container, but strangers can now find it.
It needs HTTPS, a login, a limit on messages, and a spending limit on any paid model.

## Ideas

- Several bots in one chat, with a node that picks who speaks next.
- A "who's here?" node that answers from the names on the messages.
- A check in CI that a small open model really replies.

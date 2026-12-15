---
name: sync-communications
description: Log the project's conversations with its client on the dashboard's Communications page — WhatsApp, Slack, Signal or other chats read through the Beeper Desktop MCP server, and emails read through the Proton Mail MCP server (Proton Mail Bridge) — as one entry per conversation with a summary and its raw messages, without duplicates.
when_to_use: When the user asks to "sync the communications", "log the WhatsApp / emails with the client on the dashboard", "add the latest messages with <client> to the project", or to catch the project's communication log up after a few days of exchanges.
user-invocable: true
---

# Sync communications

The dashboard (`https://dashboard.interaction-dynamics.io`) keeps each project's
communication log: one entry per conversation, with a summary of what was said or decided
and the raw messages it covers.
Clients of the project read it, so it is how they and the team share one record of what was
agreed.
This skill reads the conversations where they happen and sends the new ones to the log.

It only reads the sources: it never sends, reacts, archives or marks anything read in Beeper
or in the mailbox.
It changes nothing in the repository and opens no pull request.

## 1. Check the tools

| Server         | Tools used                                                                                    | Install                                                                                                                            |
| -------------- | --------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Dashboard      | `list_communications`, `get_communication`, `add_communication`, `add_communication_messages` | The Dashboard connector                                                                                                            |
| Beeper Desktop | `search_chats`, `get_chat`, `list_messages`, `download_attachment`                            | Beeper Desktop running, with its MCP server on                                                                                     |
| Proton Mail    | `search_messages`, `get_thread`, `get_message`                                                | `proton-mail@interaction-dynamics` plugin, Proton Mail Bridge running, Bridge password in the Keychain item `claude-proton-bridge` |

Load the tools you need with one `ToolSearch` call.
If a source's server is missing or does not answer, say so in one line and sync the other
sources; never read the source another way (its database, its files, a raw IMAP script).
If the Dashboard tools are missing `add_communication_messages` or `get_communication`, the
session holds an old tool list: ask the user to reconnect the Dashboard connector (or start
a new session), and stop.

## 2. Find the project, the client and what is already logged

1. Take the team and project slugs from the prompt.
   Otherwise call `list_teams`, then `list_integrations` on the likely projects, and take the
   one whose GitHub integration points to this repository (`git remote get-url origin`).
   If none matches, ask the user.
2. Call `list_communications` for the project.
   For every entry with messages, call `get_communication` and collect the `externalId` of
   its messages: they are what is already logged.
   Note the date of the latest entry of each channel, the language the entries are written
   in, and how they are cut (one entry per day of chat, one per email…).
3. Find who the client is: the people named in the prompt, the `participants` of the
   existing entries, the spec's stakeholders.
   Ask the user when nobody is named and the log is empty: never guess whose chats to log.

## 3. Read the chats (Beeper)

1. Find the chats with the client: `search_chats` with `scope: "participants"` and each
   client's name, then `scope: "titles"` for a group named after the project.
   Keep only the chats about this project; when one chat mixes several projects or private
   talk, ask the user before logging it.
2. Read each chat with `list_messages`, paging older with the returned cursor and
   `direction: "before"` until you reach the last message already logged (or the start of
   the chat on a first sync).
3. The chat's network gives the `channel`: WhatsApp → `whatsapp`, Slack → `slack`, any other
   (Signal, Telegram, iMessage, LinkedIn, Instagram…) → `other`.
4. For each message:
   - `externalId`: `beeper:<messageID>`;
   - `senderName`: the sender's full name; `fromTeam`: `true` when someone of the team sent
     it (`isSender`), `false` for the client;
   - `sentAt` (and `editedAt` when it was edited), with their offset;
   - `body`: the text as written, line breaks kept;
   - `reactions`: each emoji with who put it;
   - `attachments`: file name, MIME type and size; look at images with
     `download_attachment` and describe what each shows in a few words.
     The files themselves are not uploaded.
5. Skip service messages (joined, left, call missed, disappearing messages on) and messages
   deleted by their sender.

## 4. Read the emails (Proton Mail)

1. Find the client's emails with `search_messages` and `address` set to each client's address
   or domain (All Mail holds both received and sent mail), with `since` set to the day of the
   latest logged email on a later sync.
   Search the project's name with `text` too, to catch the emails of people who introduced
   or copied the client.
2. Read each conversation with `get_thread`, `includeBodies: true` (quotes are stripped by
   default).
   If a body comes back empty while the email has an HTML part, update the plugin
   (`claude plugin update proton-mail@interaction-dynamics`) and read it again.
3. For each email:
   - `externalId`: its `Message-ID`, angle brackets included;
   - `senderName`, `fromTeam`, `sentAt` from its headers;
   - `body`: the text without the quoted earlier messages and without the signature block's
     legal footer;
   - `attachments`: file name, MIME type, size and a short description from the email's
     wording (the content is never read).
4. Leave out newsletters, notifications and automatic replies.

## 5. Group and write the entries

Cut the conversations the way the log already does; on an empty log:

- **Chats**: one entry per day of conversation in each chat. Messages a few minutes past
  midnight that continue the same exchange stay with it.
- **Emails**: one entry per email, so each one keeps its own summary and its attachments.

For each new entry, call `add_communication` with:

- `channel`, and `occurredAt` = the first message's `sentAt`;
- `title`: what the conversation was about, in a few words ("Questions on the quote");
- `summary`: what was said and decided, in short paragraphs or a list, with the figures,
  dates and decisions as they were given; end with the attached files' names;
- `participants`: the full names, comma separated;
- `messages`: the raw messages, oldest first;
- `teamOnly: true` only for a conversation inside the team that names the client.

Write in the language of the entries already logged; on an empty log, in the language of
the conversation.
Never put in a summary or a message what must not be shared: passwords, codes, bank details,
identity documents. Replace them with `[removed]` and tell the user.

When new messages belong to an entry already logged (the same day of the same chat, a late
reply in the same exchange), add them with `add_communication_messages` on that entry: the
messages whose `externalId` it already keeps are skipped.
Its summary cannot be edited from here: tell the user which entries got messages their
summary does not cover.

A call takes at most 2,000 messages and 20,000 characters per message body: split a longer
conversation into several calls on the same entry, and cut a longer email body at a
paragraph, saying so at the end.

## 6. Check and report

1. Call `list_communications` again and check every new or extended entry: its
   `messageCount` matches what you sent.
2. Report in a short table: date, channel, title, number of messages, new or extended.
   Then list what you left out and why (chats or emails not about the project, removed
   sensitive details, attachments not uploaded), and the entries whose summary is now behind
   their messages.

## Red flags

- A conversation logged twice: messages sent without an `externalId`, or an entry created
  for a day that already has one.
- A chat or email not about the project logged for the client to read.
- A source read some other way than its MCP server.
- Anything sent, reacted to, archived or marked read in Beeper or in the mailbox.
- A summary in another language than the rest of the log.
- A password, code or bank detail in a summary or a raw message.

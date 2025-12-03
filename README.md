# README

## Setup instructions

- Install dependencies

```
bundle install
```

- Setup environment variables by creating a `.env.development` file.

```
BILLETTO_ACCESS_KEY_ID=xxxx
BILLETTO_ACCESS_KEY_SECRET=xxxx
CLERK_PUBLISHABLE_KEY=xxxx
CLERK_SECRET_KEY=xxxx
```

- Run `rails billetto:setup` to setup the DB and import events from the Billetto API. By default it will import 20 events. More can be added by changing the value in `lib/tasks/setup.rake`.

- Start the app using `rails s` and visit `http://localhost:3000`.

## Implementation details / Design choices / Assumptions

### Billetto API Integration

- `FetchEventsService` fetches events, validates response, handles JSON parsing and error handling.
- `IngestEventsService` maps the response and creates Event records in the DB. I have used `find_or_initialize_by` assuming unique billetto_id to prevent creating duplicate events.

### Clerk Authentication

- I decided to only use the Clerk's Ruby SDK and HTTP client, and not use the frontend library as frontend was not a priority for this assignment.
- I have kept sign in logic simple by just using username password.
- Password should be of 8 characters or more.
- Sign in / Sign up behaves the same. If already exists, it signs you in. If not, then creates the user and then signs you in.
- I have skipped email verification.
- `sessions_controller` is used for signin / sign out.
- `ClerkAuthService` handles the user creation / authentication part.
- I faced issues with the Clerk's ruby gem as things weren't working as mentioned in the documentation. I had to look into more detail in the implementation of the gem and do some workarounds.
- After user creation / authentication, `session_controller` sets the user details in the session store.

### Rails Event Store

- I followed the default way of implementing Rails Event Store core from their official site. I didn't follow the Billetto developer guidelines as quite a few things like Fact events, command_bus etc were abstract because of the lack of access to the codebase.
- Added 2 events - `EventUpvoted` and `EventDownvoted`.
- `votes_controller` checks if user is authenticated and then publishes the upvote/downvote event to the event store. It also ensures that the user should be able to perform the upvote/downvote event only once.
- Side effects are handled using handlers - `UpdateUpvoteCount` and `UpdateDownvoteCount`. These update the `EventVoteCount`. This keeps the domain logic write-only and computation to the read side.
- Currently the app has a flaw where the user can't cancel the upvote/downvote. I was a bit confused as to how to handle it as we shouldn't be deleting the published events. I had a few other approaches in mind to handle the situation but decided to set them aside to stay within the timebox.

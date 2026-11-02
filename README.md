# User Visibility Restriction Plugin

## Description

Hides a user's **login** and **email** from everyone except:

- admins,
- the user themselves,
- members of a configurable staff group.

Everyone else (anonymous visitors, customers) still sees the profile page and
the `/users/:id.json` API response, just without those two fields. A user who
ticked "Hide my email address" keeps it hidden from staff too; admins still
get it through the API, as in core.

Which users anyone can open at all is still governed by core's per-role
"Users visibility" setting.

## Installation

1. Put the plugin in `plugins/redmine_plugin_user_visibility` (the directory
   name must match the registered plugin id).
2. Restart Redmine.
3. Administration > Plugins > Redmine User Visibility Restriction >
   Configure: pick the staff group. Until a group is chosen, only admins and
   the user themselves see logins and emails.

## How it works

The plugin overrides `users/show.html.erb` and `users/show.api.rsb` with
copies of Redmine 6.1's views in which only the login and email lines are
changed. `test/unit/view_overrides_test.rb` undoes those edits and compares the
result with the running Redmine's own views, so a Redmine upgrade that changes
either view fails the test; refresh the copies from the new core views and
re-apply the two edits.

## Tests

From the Redmine root:

    bundle exec rails test plugins/redmine_plugin_user_visibility/test

## Compatibility

- Redmine 6.1+

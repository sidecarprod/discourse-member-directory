# Discourse Member Directory

A Discourse plugin that replaces the default `/u` user directory with a configurable member card grid.

## Features

- Grid of member cards with avatars, name, username, title, bio, location, and more
- Admin-configurable field visibility — toggle each field on/off from Admin → Settings
- Adjustable number of cards per row (2–6)
- Search members by name
- Responsive layout (adapts to mobile automatically)
- Load more pagination

## Installation

Add this to your `/var/discourse/containers/app.yml` under the plugins section:

```yaml
- git clone https://github.com/yourorg/discourse-member-directory.git
```

Then rebuild:

```bash
cd /var/discourse && ./launcher rebuild app
```

## Configuration

After installing, go to **Admin → Settings** and search for `member_directory` to see all available options:

| Setting | Default | Description |
|---|---|---|
| `member_directory_show_name` | ✅ | Show full name on card |
| `member_directory_show_username` | ✅ | Show @username on card |
| `member_directory_show_title` | ✅ | Show member title/flair |
| `member_directory_show_bio` | ❌ | Show bio excerpt |
| `member_directory_show_location` | ✅ | Show location |
| `member_directory_show_website` | ❌ | Show website link |
| `member_directory_show_post_count` | ❌ | Show post count stat |
| `member_directory_show_likes_received` | ❌ | Show likes received stat |
| `member_directory_show_join_date` | ❌ | Show join date stat |
| `member_directory_show_last_seen` | ❌ | Show last seen stat |
| `member_directory_cards_per_row` | 4 | Cards per row (2–6) |
| `member_directory_hide_current_user` | ❌ | Hide logged-in user from grid |

## Extending with Novi AMS Data

To display Novi membership data (membership type, expiry, company, etc.) on cards, this plugin can be extended with a Novi API sync. See the `NOVI_INTEGRATION.md` file for details.

import Component from "@glimmer/component";
import { inject as service } from "@ember/service";
import { action } from "@ember/object";
import { tracked } from "@glimmer/tracking";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import dIcon from "discourse-common/helpers/d-icon";
import routeAction from "discourse/helpers/route-action";
import i18n from "discourse-common/helpers/i18n";
import { on } from "@ember/modifier";
import { fn } from "@ember/helper";

export default class MemberDirectory extends Component {
  @service currentUser;
  @service siteSettings;

  @tracked members = [];
  @tracked loading = true;
  @tracked page = 0;
  @tracked canLoadMore = true;
  @tracked order = "days_visited";
  @tracked asc = false;
  @tracked searchTerm = "";

  constructor() {
    super(...arguments);
    this.loadMembers();
  }

  get settings() {
    return this.siteSettings;
  }

  get showName() {
    return this.siteSettings.member_directory_show_name;
  }

  get showUsername() {
    return this.siteSettings.member_directory_show_username;
  }

  get showTitle() {
    return this.siteSettings.member_directory_show_title;
  }

  get showBio() {
    return this.siteSettings.member_directory_show_bio;
  }

  get showLocation() {
    return this.siteSettings.member_directory_show_location;
  }

  get showWebsite() {
    return this.siteSettings.member_directory_show_website;
  }

  get showPostCount() {
    return this.siteSettings.member_directory_show_post_count;
  }

  get showLikesReceived() {
    return this.siteSettings.member_directory_show_likes_received;
  }

  get showJoinDate() {
    return this.siteSettings.member_directory_show_join_date;
  }

  get showLastSeen() {
    return this.siteSettings.member_directory_show_last_seen;
  }

  get cardsPerRow() {
    return this.siteSettings.member_directory_cards_per_row || 4;
  }

  get gridStyle() {
    return `grid-template-columns: repeat(${this.cardsPerRow}, 1fr);`;
  }

  async loadMembers(reset = false) {
    if (reset) {
      this.page = 0;
      this.members = [];
      this.canLoadMore = true;
    }

    if (!this.canLoadMore) return;

    this.loading = true;

    try {
      const result = await ajax("/directory_items.json", {
        data: {
          period: "all",
          order: this.order,
          asc: this.asc,
          page: this.page,
          name: this.searchTerm || undefined,
        },
      });

      let newMembers = result.directory_items.map((item) => ({
        ...item.user,
        post_count: item.post_count,
        likes_received: item.likes_received,
        days_visited: item.days_visited,
        topics_entered: item.topics_entered,
        topic_count: item.topic_count,
      }));

      if (this.siteSettings.member_directory_hide_current_user && this.currentUser) {
        newMembers = newMembers.filter(
          (m) => m.username !== this.currentUser.username
        );
      }

      this.members = [...this.members, ...newMembers];
      this.canLoadMore = result.directory_items.length >= 50;
      this.page++;
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.loading = false;
    }
  }

  @action
  async search(event) {
    this.searchTerm = event.target.value;
    await this.loadMembers(true);
  }

  @action
  async loadMore() {
    await this.loadMembers();
  }

  @action
  avatarUrl(user) {
    if (!user.avatar_template) return "/images/avatar.png";
    return user.avatar_template.replace("{size}", "120");
  }

  @action
  formatDate(dateStr) {
    if (!dateStr) return "";
    return new Date(dateStr).toLocaleDateString(undefined, {
      year: "numeric",
      month: "short",
      day: "numeric",
    });
  }

  <template>
    <div class="member-directory">
      <div class="member-directory-search">
        <input
          type="text"
          placeholder="Search members..."
          class="member-directory-search-input"
          {{on "input" this.search}}
        />
        {{dIcon "search"}}
      </div>

      {{#if this.loading}}
        <div class="member-directory-loading">
          <div class="spinner"></div>
        </div>
      {{else if this.members.length}}
        <div class="member-card-grid" style={{this.gridStyle}}>
          {{#each this.members as |member|}}
            <a href="/u/{{member.username}}" class="member-card">
              <div class="member-card-avatar">
                <img
                  src={{this.avatarUrl member}}
                  alt={{member.username}}
                  loading="lazy"
                />
              </div>

              <div class="member-card-body">
                {{#if this.showName}}
                  <div class="member-card-name">
                    {{member.name}}
                  </div>
                {{/if}}

                {{#if this.showUsername}}
                  <div class="member-card-username">
                    @{{member.username}}
                  </div>
                {{/if}}

                {{#if this.showTitle}}
                  {{#if member.title}}
                    <div class="member-card-title">
                      {{member.title}}
                    </div>
                  {{/if}}
                {{/if}}

                {{#if this.showBio}}
                  {{#if member.bio_excerpt}}
                    <div class="member-card-bio">
                      {{member.bio_excerpt}}
                    </div>
                  {{/if}}
                {{/if}}

                {{#if this.showLocation}}
                  {{#if member.location}}
                    <div class="member-card-meta">
                      {{dIcon "map-marker-alt"}} {{member.location}}
                    </div>
                  {{/if}}
                {{/if}}

                {{#if this.showWebsite}}
                  {{#if member.website}}
                    <div class="member-card-meta">
                      {{dIcon "globe"}}
                      <a href={{member.website}} target="_blank" rel="noopener noreferrer">
                        {{member.website_name}}
                      </a>
                    </div>
                  {{/if}}
                {{/if}}
              </div>

              {{#if (or this.showPostCount this.showLikesReceived this.showJoinDate this.showLastSeen)}}
                <div class="member-card-stats">
                  {{#if this.showPostCount}}
                    <div class="member-card-stat">
                      <span class="stat-value">{{member.post_count}}</span>
                      <span class="stat-label">Posts</span>
                    </div>
                  {{/if}}

                  {{#if this.showLikesReceived}}
                    <div class="member-card-stat">
                      <span class="stat-value">{{member.likes_received}}</span>
                      <span class="stat-label">Likes</span>
                    </div>
                  {{/if}}

                  {{#if this.showJoinDate}}
                    <div class="member-card-stat">
                      <span class="stat-value">{{this.formatDate member.created_at}}</span>
                      <span class="stat-label">Joined</span>
                    </div>
                  {{/if}}

                  {{#if this.showLastSeen}}
                    <div class="member-card-stat">
                      <span class="stat-value">{{this.formatDate member.last_seen_at}}</span>
                      <span class="stat-label">Last seen</span>
                    </div>
                  {{/if}}
                </div>
              {{/if}}
            </a>
          {{/each}}
        </div>

        {{#if this.canLoadMore}}
          <div class="member-directory-load-more">
            <button
              class="btn btn-default"
              {{on "click" this.loadMore}}
              disabled={{this.loading}}
            >
              Load More Members
            </button>
          </div>
        {{/if}}
      {{else}}
        <div class="member-directory-empty">
          <p>No members found.</p>
        </div>
      {{/if}}
    </div>
  </template>
}

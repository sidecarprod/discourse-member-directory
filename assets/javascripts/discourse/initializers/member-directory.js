import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "member-directory",

  initialize() {
    withPluginApi("1.0.0", (api) => {
      // Hide the default directory table when our plugin is active
      api.onPageChange((url) => {
        if (url === "/u" || url.startsWith("/u?")) {
          const style = document.getElementById("hide-default-directory");
          if (!style) {
            const el = document.createElement("style");
            el.id = "hide-default-directory";
            el.textContent = `.directory-table, .directory-table-wrapper, .d-section-page-header { display: none !important; }`;
            document.head.appendChild(el);
          }
        } else {
          const el = document.getElementById("hide-default-directory");
          if (el) el.remove();
        }
      });
    });
  },
};

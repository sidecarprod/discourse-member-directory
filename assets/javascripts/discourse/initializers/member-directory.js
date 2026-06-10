import { withPluginApi } from "discourse/lib/plugin-api";
import MemberDirectory from "../components/member-directory";

export default {
  name: "member-directory",

  initialize() {
    withPluginApi("1.0.0", (api) => {
      // Replace the directory page component
      api.renderInOutlet("directory-column-header", <template></template>);

      // Override the users directory route to use our component
      api.modifyClass("route:users", {
        pluginId: "member-directory",
        renderTemplate() {
          this.render("member-directory-wrapper");
        },
      });
    });
  },
};

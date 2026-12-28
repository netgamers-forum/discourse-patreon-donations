import { service } from "@ember/service";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import DiscourseRoute from "discourse/routes/discourse";

export default class PatreonStatsRoute extends DiscourseRoute {
  @service currentUser;
  @service router;

  beforeModel() {
    if (!this.currentUser) {
      this.router.replaceWith("login");
    }
  }

  model() {
    return ajax("/patreon-stats.json").catch(error => {
      if (error.jqXHR && error.jqXHR.status === 403) {
        this.router.replaceWith("discovery");
        return { error: true, message: "You are not authorized to view this page." };
      }
      popupAjaxError(error);
      return {
        error: true,
        message: error.jqXHR?.responseJSON?.errors?.[0] || "Unable to fetch statistics"
      };
    });
  }
}

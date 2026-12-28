import dIcon from "discourse/ui-kit/helpers/d-icon";
import formatChange from "../helpers/format-change";
import formatDatetime from "../helpers/format-datetime";
import formatPatronChange from "../helpers/format-patron-change";
import monthName from "../helpers/month-name";
import multiply from "../helpers/multiply";

export default <template>
  <div class="patreon-stats-page">
    <h1>Patreon Donation Summary</h1>

    {{#if @controller.model.error}}
      <div class="patreon-stats-error">
        <p class="error-message">⚠️ {{@controller.model.message}}</p>
        <p>Please check the Discourse logs for more details or contact an administrator.</p>
      </div>
    {{/if}}

    {{#if @controller.model.stats}}
      <div class="patreon-stats-grid">
        <div class="stat-card">
          <h3>Current Active Patrons</h3>
          <p class="stat-value">{{@controller.model.stats.active_patron_count}}</p>
        </div>

        <div class="stat-card">
          <h3>Patron Changes</h3>
          <p class="stat-value">{{formatPatronChange @controller.model.stats.patrons_joined @controller.model.stats.patrons_left}}</p>
        </div>

        <div class="stat-card">
          <span class="patreon-info-tooltip">{{dIcon "circle-info"}}
            <span class="patreon-tooltip-content">This is an estimate based on the pledge amounts of active patrons. Patreon does not expose actual transaction data via its API, so if any payments are declined or fail, the actual amount received will be lower.</span>
          </span>
          <h3>Next Month Estimate</h3>
          <p class="stat-value">{{@controller.model.stats.currency}} {{multiply @controller.model.stats.monthly_estimate 1}}</p>
        </div>

        <div class="stat-card">
          <h3>Change from Last Month</h3>
          <p class="stat-value">{{formatChange @controller.model.stats.monthly_change}}</p>
        </div>
      </div>

      <div class="patreon-breakdown patrons-breakdown">
        <h3>Patrons Breakdown</h3>
        <div class="breakdown-table">
          {{#each @controller.model.stats.tier_breakdown as |tier|}}
            <div class="breakdown-row">
              <span class="breakdown-label">{{tier.title}} ({{@controller.model.stats.currency}} {{tier.amount}})</span>
              <span class="breakdown-value">{{tier.count}}</span>
            </div>
          {{/each}}
          {{#if @controller.model.stats.free_member_count}}
            <div class="breakdown-row">
              <span class="breakdown-label">Free members</span>
              <span class="breakdown-value">{{@controller.model.stats.free_member_count}}</span>
            </div>
          {{/if}}
          <div class="breakdown-row total">
            <span class="breakdown-label">Total active patrons</span>
            <span class="breakdown-value">{{@controller.model.stats.active_patron_count}}</span>
          </div>
        </div>
      </div>

      <div class="patreon-breakdown">
        <h3>Revenue Breakdown</h3>
        <div class="breakdown-content">
          <p class="breakdown-fees-note">Note: Patreon also deducts <a href="https://support.patreon.com/hc/en-us/articles/11111747095181-Creator-fees-overview" target="_blank" rel="noopener noreferrer">payment processing fees</a> per transaction before payout, which vary by payment method and currency.</p>
          <div class="breakdown-table">
            <div class="breakdown-row">
              <span class="breakdown-label">Estimated next month revenue:</span>
              <span class="breakdown-value">{{@controller.model.stats.currency}} {{multiply @controller.model.stats.monthly_estimate 1}}</span>
            </div>
            <div class="breakdown-row deduction">
              <span class="breakdown-label">Less platform fee ({{@controller.siteSettings.patreon_donations_platform_fee_percentage}}%):</span>
              <span class="breakdown-value">-{{@controller.model.stats.currency}} {{multiply @controller.model.stats.platform_fee 1}}</span>
            </div>
            <div class="breakdown-row subtotal">
              <span class="breakdown-label">After platform fee:</span>
              <span class="breakdown-value">{{@controller.model.stats.currency}} {{multiply @controller.model.stats.after_platform_fee 1}}</span>
            </div>
            <div class="breakdown-row deduction">
              <span class="breakdown-label">Less taxes ({{@controller.siteSettings.patreon_donations_tax_rate_percentage}}%):</span>
              <span class="breakdown-value">-{{@controller.model.stats.currency}} {{multiply @controller.model.stats.tax_amount 1}}</span>
            </div>
            <div class="breakdown-row total">
              <span class="breakdown-label">Net income available:</span>
              <span class="breakdown-value">{{@controller.model.stats.currency}} {{multiply @controller.model.stats.net_income 1}}</span>
            </div>
          </div>
          {{#if @controller.model.stats.recently_declined_count}}
            <p class="breakdown-declined-note">{{dIcon "circle-exclamation"}} {{@controller.model.stats.recently_declined_count}} declined payment(s) in the last 25 days totalling ~{{@controller.model.stats.currency}} {{multiply @controller.model.stats.recently_declined_amount 1}} (based on tier). These patrons may need to update their payment method.</p>
          {{/if}}
        </div>
      </div>

      {{#if @controller.model.monthly_history}}
        <div class="patreon-monthly-history">
          <h2>Monthly History (Last 12 Months)</h2>
          {{#if @controller.model.monthly_history.length}}
            <div class="monthly-history-table">
              <table>
                <thead>
                  <tr>
                    <th>Month</th>
                    <th>Patrons</th>
                    <th>Changes</th>
                    <th>Declined</th>
                    <th>Est. Amount</th>
                    <th>Est. Net</th>
                  </tr>
                </thead>
                <tbody>
                  {{#each @controller.model.monthly_history as |record|}}
                    <tr>
                      <td>{{#if record.snapshot_taken_at}}<span class="snapshot-time-tooltip">{{dIcon "clock"}}<span class="snapshot-time-content">Snapshot taken: {{formatDatetime record.snapshot_taken_at}}</span></span> {{/if}}{{monthName record.month}} {{record.year}}</td>
                      <td>{{record.patron_count}}</td>
                      <td>{{formatPatronChange record.patrons_joined record.patrons_left}}</td>
                      <td>{{#if record.declined_count}}<span class="change-negative">{{record.declined_count}}</span>{{else}}0{{/if}}</td>
                      <td>{{@controller.model.stats.currency}} {{multiply record.total_amount 1}}</td>
                      <td>{{#if record.net_amount}}{{@controller.model.stats.currency}} {{multiply record.net_amount 1}}{{else}}N/A{{/if}}</td>
                    </tr>
                  {{/each}}
                </tbody>
              </table>
            </div>
          {{else}}
            <div class="no-history-message">
              <p>No historical data available yet. Monthly snapshots will accumulate over time as the sync job runs.</p>
              <p>Historical data is created automatically at the beginning of each month.</p>
            </div>
          {{/if}}
        </div>
      {{/if}}
    {{else}}
      <div class="patreon-stats-error">
        <p>No stats data available</p>
      </div>
    {{/if}}

    <div class="patreon-stats-footer">
      <a href="https://github.com/netgamers-forum/discourse-patreon-donations" target="_blank" rel="noopener noreferrer">{{dIcon "fab-github"}}</a>
    </div>
  </div>
</template>

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { setImmediate } from "node:timers/promises";
import { runInNewContext } from "node:vm";
import { test } from "node:test";

const page = new URL("../drivers/light_group/www/html/index.html", import.meta.url);
const html = readFileSync(page, "utf8");
const script = html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
assert.ok(script, "the Settings tab has an inline script");

const agentsPath = "/api/v1/items?query=" + encodeURIComponent('{"type":9}');
const scenesPath = "/api/v1/agents/advanced_lighting";
const agents = [{ id: 12, filename: "control4_agent_adv_lighting.c4i" }];
const evening = { scene_id: 23, name: "Evening" };
const eveningDetail = {
  all_members: {
    AdvSceneMember: {
      device_id: 34,
      all_elements: {
        element: [
          { levelEnabled: true, level: 80 },
          { levelEnabled: true, level: 45, colorEnabled: true, colorMode: 1, colorTemperature: 3000 },
        ],
      },
    },
  },
};

// The page kit tests its own authentication. Here the Settings tab runs with scripted controller replies.
function openPage(responses) {
  const elements = new Map();
  const requests = [];
  const commands = [];
  const errors = [];
  let handlers;

  function element(id) {
    if (!elements.has(id)) {
      const listeners = new Map();
      elements.set(id, { value: "", listeners, addEventListener: (name, callback) => listeners.set(name, callback) });
    }
    return elements.get(id);
  }

  runInNewContext(script, {
    document: { getElementById: element },
    console: { error: (_message, error) => errors.push(error) },
    Kit: {
      apiHost: "controller",
      esc: String,
      initTabs() {},
      initPropertiesCard() {},
      demoMode() {},
      connectDriver(options) { handlers = options.handlers; },
      async getJson(path) {
        requests.push(path);
        assert.ok(responses.has(path), `Unexpected request to ${path}`);
        const response = responses.get(path);
        if (response instanceof Error) throw response;
        return response;
      },
      sendCommand(command, params) { commands.push({ command, params: structuredClone(params) }); },
    },
  }, { filename: page.pathname });

  handlers.GROUP_DATA({ total: 0, cycle: { known: 1, scenes: [{ id: 20, name: "Saved Office Scene", included: true }] } });
  return { element, requests, commands, errors, refresh: element("c-refresh").listeners.get("click") };
}

test("Scenes refresh saves the controller catalog with each light's final target", async () => {
  const detailPath = `${scenesPath}/23`;
  const tab = openPage(new Map([[agentsPath, agents], [scenesPath, [evening]], [detailPath, eveningDetail]]));

  tab.refresh();
  assert.equal(tab.element("c-read").textContent, "Reading...");
  await setImmediate();

  assert.deepEqual(tab.requests, [agentsPath, scenesPath, detailPath]);
  assert.deepEqual(tab.errors, []);
  assert.deepEqual(tab.commands, [{
    command: "SET_SCENES",
    params: { agentId: 12, scenes: [{ id: 23, name: "Evening", members: [34], targets: { 34: { level: 45, kelvin: 3000 } } }] },
  }]);
});

test("a failed detail read leaves the saved scene cycle intact", async () => {
  const unavailable = new Error("Scene detail unavailable");
  const tab = openPage(new Map([
    [agentsPath, agents],
    [scenesPath, [evening, { scene_id: 24, name: "Unavailable" }]],
    [`${scenesPath}/23`, eveningDetail],
    [`${scenesPath}/24`, unavailable],
  ]));
  const savedList = tab.element("c-list").innerHTML;

  tab.refresh();
  await setImmediate();

  assert.deepEqual(tab.errors, [unavailable]);
  assert.deepEqual(tab.commands, []);
  assert.equal(tab.element("c-list").innerHTML, savedList);
  assert.equal(tab.element("c-read").textContent, "1 read");
});

#!/bin/bash
set -euo pipefail

# Orca keeps its settings in a database only the running app may write, and its
# CLI cannot change them. So this calls the app's internal, undocumented socket
# API, which an Orca update may break. Runs on every apply, like the plugins.
# shellcheck disable=SC2016
mise exec -- node --input-type=module -e '
  import { readFileSync } from "node:fs";
  import { connect } from "node:net";

  const [dataPath, modelId] = process.argv.slice(1);
  const exit = (code, message) => {
    console.error(message);
    process.exit(code);
  };

  function readRuntime() {
    const text = readFileSync(`${dataPath}/orca-runtime.json`, "utf8");
    try {
      return JSON.parse(text);
    } catch {
      // The parser error quotes the file, which holds the auth token.
      throw new Error("orca-runtime.json is not valid JSON");
    }
  }

  async function call(method, params) {
    const { transports, authToken } = readRuntime();
    const { endpoint } = transports.find(({ kind }) => kind === "unix");
    const socket = connect(endpoint).setEncoding("utf8");
    socket.write(JSON.stringify({ id: method, authToken, method, params }) + "\n");
    let buffer = "";
    for await (const chunk of socket) {
      const lines = (buffer + chunk).split("\n");
      buffer = lines.pop();
      const reply = lines.map((line) => JSON.parse(line)).find((line) => !line._keepalive);
      if (reply?.ok) return reply.result;
      if (reply) throw new Error(`${method}: ${JSON.stringify(reply.error)}`);
    }
    throw new Error(`${method}: Orca closed the connection without answering`);
  }

  // For the whole script, because keepalives would reset a socket timeout.
  setTimeout(() => exit(1, "Orca did not answer within 20 seconds."), 20_000).unref();

  try {
    const { enabled, selectedModelId, models } = await call("speech.models.list", {});
    const model = models.find(({ id }) => id === modelId);
    if (!model) throw new Error(`Orca no longer offers the model ${modelId}`);
    if (!enabled || selectedModelId !== modelId) {
      await call("speech.dictation.setup", { enabled: true, modelId });
    }
    if (["not-downloaded", "error"].includes(model.status)) {
      await call("speech.models.download", { modelId });
      console.log("Orca is downloading its dictation model (about 890 MB).");
    }
  } catch (error) {
    // A crashed Orca leaves its runtime file, and maybe its socket, behind.
    if (["ENOENT", "ECONNREFUSED"].includes(error.code)) {
      exit(0, "Orca is not running, so dictation was not checked. Open it and apply again.");
    }
    exit(1, `Could not set up Orca dictation: ${error.message}`);
  }
' "${ORCA_USER_DATA_PATH:-$HOME/.config/orca}" whisper-large-v3-turbo

(function () {
  const config = window.CourseFormsConfig || {};
  const participantKey = config.participantStorageKey || "course_participant";
  const draftPrefix = config.draftStoragePrefix || "course_note";

  function storageAvailable() {
    try {
      const testKey = "__course_storage_test__";
      window.localStorage.setItem(testKey, "1");
      window.localStorage.removeItem(testKey);
      return true;
    } catch (error) {
      return false;
    }
  }

  const canStore = storageAvailable();

  function getPageKey() {
    return window.location.pathname.replace(/\/$/, "/index");
  }

  function getParticipantId() {
    if (!canStore) return "";
    return window.localStorage.getItem(participantKey) || "";
  }

  function setParticipantId(value) {
    if (!canStore) return;
    window.localStorage.setItem(participantKey, value.trim());
  }

  function getDraftKey(textarea) {
    return `${draftPrefix}:${getPageKey()}:${textarea.id || textarea.name}`;
  }

  function findLabelText(textarea) {
    if (textarea.id) {
      const label = document.querySelector(`label[for="${CSS.escape(textarea.id)}"]`);
      if (label) return label.textContent.trim();
    }

    return textarea.getAttribute("aria-label") || textarea.placeholder || "Response";
  }

  function getActivityTitle(container) {
    if (container.dataset.activityTitle) return container.dataset.activityTitle;

    const genericHeadings = new Set(["Purpose", "Instructions"]);
    const heading = container.querySelector("h2, h3, h4");
    if (heading && !genericHeadings.has(heading.textContent.trim())) {
      return heading.textContent.trim();
    }

    let sibling = container.previousElementSibling;
    while (sibling) {
      if (/^H[2-4]$/.test(sibling.tagName)) {
        return sibling.textContent.trim();
      }
      sibling = sibling.previousElementSibling;
    }

    return heading ? heading.textContent.trim() : document.title.replace(/\s+-\s+.*$/, "");
  }

  function getActivityId(container, fallbackPrefix) {
    if (container.dataset.activityId) return container.dataset.activityId;

    const firstTextarea = container.querySelector("textarea");
    if (firstTextarea && firstTextarea.id) return firstTextarea.id;

    return fallbackPrefix;
  }

  function collectResponses(container) {
    return Array.from(container.querySelectorAll("textarea.note-box"))
      .map((textarea) => {
        const label = findLabelText(textarea);
        const value = textarea.value.trim();
        return value ? `${label}\n${value}` : "";
      })
      .filter(Boolean)
      .join("\n\n");
  }

  function isFormConfigured() {
    const form = config.googleForm || {};
    const fields = form.fields || {};
    return Boolean(
      form.prefilledUrl &&
        fields.participantId &&
        fields.cohort &&
        fields.activityId &&
        fields.activityTitle &&
        fields.responseText
    );
  }

  function buildFormUrl(payload) {
    const form = config.googleForm;
    const fields = form.fields;
    const url = new URL(form.prefilledUrl);
    url.searchParams.set(fields.participantId, payload.participantId);
    url.searchParams.set(fields.cohort, payload.cohort);
    if (fields.session) {
      url.searchParams.set(fields.session, payload.session);
    }
    url.searchParams.set(fields.activityId, payload.activityId);
    url.searchParams.set(fields.activityTitle, payload.activityTitle);
    url.searchParams.set(fields.responseText, payload.responseText);
    return url.toString();
  }

  function submitResponseForm(payload, statusElement) {
    if (!isFormConfigured()) {
      if (statusElement) {
        statusElement.textContent = "Submission system not configured. Please see FACILITATOR_SETUP.md.";
        statusElement.style.color = "var(--course-gold, #b46f18)";
      }
      console.warn("Google Form integration is not configured. Please refer to FACILITATOR_SETUP.md for setup instructions.");
      return false;
    }

    const formUrl = config.googleForm.prefilledUrl.replace(/\/viewform/, "/formResponse");

    let iframe = document.getElementById("hidden-form-iframe");
    if (!iframe) {
      iframe = document.createElement("iframe");
      iframe.id = "hidden-form-iframe";
      iframe.name = "hidden-form-iframe";
      iframe.style.display = "none";
      document.body.appendChild(iframe);
    }

    const form = document.createElement("form");
    form.action = formUrl;
    form.method = "POST";
    form.target = "hidden-form-iframe";
    form.style.display = "none";

    const fields = config.googleForm.fields;
    const addField = (name, value) => {
      if (name) {
        const input = document.createElement("input");
        input.type = "hidden";
        input.name = name;
        input.value = value;
        form.appendChild(input);
      }
    };

    addField(fields.participantId, payload.participantId);
    addField(fields.cohort, payload.cohort);
    if (fields.session) {
      addField(fields.session, payload.session);
    }
    addField(fields.activityId, payload.activityId);
    addField(fields.activityTitle, payload.activityTitle);
    addField(fields.responseText, payload.responseText);

    document.body.appendChild(form);
    form.submit();

    setTimeout(() => {
      form.remove();
    }, 100);

    return true;
  }

  function clearDrafts(textareas) {
    if (!canStore) return;

    textareas.forEach((textarea) => {
      if (!textarea.id && !textarea.name) return;
      window.localStorage.removeItem(getDraftKey(textarea));
      textarea.value = "";
    });
  }

  function addParticipantPanel(main, textareas) {
    const panel = document.createElement("section");
    panel.className = "participant-panel";
    panel.innerHTML = `
      <div>
        <h2>Participant workspace</h2>
        <p>Save your participant code before sending an activity response. Drafts remain on this device.</p>
      </div>
      <label class="participant-code-label" for="participant-code">Participant code</label>
      <input id="participant-code" class="participant-code-input" type="text" autocomplete="off" placeholder="Example: P01">
      <button type="button" class="btn btn-primary" id="save-participant-code">Save code</button>
      <button type="button" class="btn btn-outline-secondary" id="clear-drafts">Clear drafts</button>
      <p class="participant-status" id="participant-status" role="status"></p>
    `;

    const firstChild = main.firstElementChild;
    if (firstChild) {
      firstChild.insertAdjacentElement("afterend", panel);
    } else {
      main.appendChild(panel);
    }

    const input = panel.querySelector("#participant-code");
    const status = panel.querySelector("#participant-status");
    input.value = getParticipantId();

    panel.querySelector("#save-participant-code").addEventListener("click", () => {
      setParticipantId(input.value);
      status.textContent = input.value.trim()
        ? "Participant code saved on this device."
        : "Participant code cleared.";
    });

    panel.querySelector("#clear-drafts").addEventListener("click", () => {
      clearDrafts(textareas);
      status.textContent = "Drafts cleared from this device.";
      status.style.color = "";
    });
  }

  function enableDraftSaving(textareas) {
    textareas.forEach((textarea) => {
      if (!textarea.id && !textarea.name) return;

      const key = getDraftKey(textarea);
      if (canStore) {
        const saved = window.localStorage.getItem(key);
        if (saved && !textarea.value) textarea.value = saved;
      }

      textarea.addEventListener("input", () => {
        if (canStore) window.localStorage.setItem(key, textarea.value);
      });
    });
  }

  function addActivitySubmitButtons() {
    const activityCards = Array.from(document.querySelectorAll(".activity-card"))
      .filter((card) => card.querySelector("textarea.note-box"));

    activityCards.forEach((card, index) => {
      const button = card.querySelector(".submit-activity-response") || document.createElement("button");
      if (!button.parentElement) {
        button.type = "button";
        button.className = "btn btn-primary submit-activity-response";
        button.textContent = "Send activity response";
      }

      const status = card.querySelector(".activity-submit-status") || document.createElement("p");
      status.className = "activity-submit-status";
      status.setAttribute("role", "status");

      if (button.dataset.bound === "true") return;

      button.addEventListener("click", () => {
        const participantId = getParticipantId();
        if (!participantId) {
          status.textContent = "Save your participant code before sending this activity.";
          status.style.color = "";
          return;
        }

        const responseText = collectResponses(card);
        if (!responseText) {
          status.textContent = "Add a response before sending this activity.";
          status.style.color = "";
          return;
        }

        status.textContent = "Sending response...";
        status.style.color = "";
        button.disabled = true;

        const success = submitResponseForm({
          participantId,
          cohort: config.defaults?.cohort || "",
          session: config.defaults?.session || "",
          activityId: getActivityId(card, `activity-${index + 1}`),
          activityTitle: getActivityTitle(card),
          responseText
        }, status);

        if (success) {
          status.textContent = "Submission sent. Google Forms will add it to the response sheet.";
          status.style.color = "var(--course-green, #2f7d67)";
        }

        window.setTimeout(() => {
          button.disabled = false;
        }, 2000);
      });

      button.dataset.bound = "true";

      let actions = card.querySelector(".activity-actions");
      if (!actions) {
        actions = document.createElement("div");
        actions.className = "activity-actions";
        card.appendChild(actions);
      }

      if (!actions.contains(button)) actions.appendChild(button);
      if (!actions.contains(status)) actions.appendChild(status);
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    const textareas = Array.from(document.querySelectorAll("textarea.note-box"));
    if (textareas.length === 0) return;

    enableDraftSaving(textareas);

    const main = document.querySelector("main.content");
    if (main) addParticipantPanel(main, textareas);

    addActivitySubmitButtons();
  });
})();

window.CourseFormsConfig = {
  participantStorageKey: "nihr_oral_health_participant",
  draftStoragePrefix: "nihr_oral_health_note",

  /*
   * Same Google Form as Sessions 1-3. Only the `session` default changes.
   * Fields collected:
   * - Participant code
   * - Cohort
   * - Session
   * - Activity ID
   * - Activity title
   * - Response text
   */
  googleForm: {
    prefilledUrl: "https://docs.google.com/forms/d/e/1FAIpQLSdDLa_wbYUMstkdG8wG_lvMTQGT7Guf0ko-NWfD8mf1kBUw2w/viewform?usp=pp_url",
    fields: {
      participantId: "entry.615953059",
      cohort: "entry.657893807",
      session: "entry.611486702",
      activityId: "entry.482077180",
      activityTitle: "entry.382623226",
      responseText: "entry.577832282"
    }
  },

  defaults: {
    cohort: "pilot-cohort",
    session: "Session 4"
  }
};

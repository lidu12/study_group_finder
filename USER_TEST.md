# User test — Study Group Finder



- Tester: Lidiya Aramde, project coordinator

- Date: [enter the date you tested]

- Device: [enter your Android phone model]

- Build: Signed production APK. The persistence fix was retested on commit `5f8eed6`.



| Task | Observed result |

|---|---|

| Find a study group | Flutter & Dart Pioneers appeared in Find Groups. |

| Create a study session | The app attached a location after permission was allowed. With permission denied, typing Campus Library still let me publish a session. |

| Generate an AI study plan | The planner generated an agenda for Flutter navigation. |



## Problems found and follow-up



1\. A published session disappeared after closing the first build. We connected the app to local storage at startup, rebuilt it, and confirmed that a new session stayed after closing and reopening the updated app.

2\. The first GPS attempt timed out. The app offered a typed meeting place. A later attempt attached a location successfully, and I also verified that I could publish with location permission denied.


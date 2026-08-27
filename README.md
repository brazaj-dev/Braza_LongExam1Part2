# braza_advmobprog_longexam1

A new Flutter project.

The Models set up the structure for core data like users, posts, and comments, while Services fetch or save that data through the API and map raw JSON into model instances. Screens pull it all together by invoking services, handling state management like loading spinners or errors, and feeding the resulting models down to UI Widgets like PostCard to render the Flutter interface. Currently, the News Feed uses local mock data for testing posts, whereas the Profile and Detail screens actively hit the API to fetch live posts and comments.
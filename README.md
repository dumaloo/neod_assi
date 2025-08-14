# neod_assi

A Flutter project.

## Instructions to Run

1. **Download the project** and navigate to its root directory.
2. **Place the `.env` file** in the root of the project.
3. **Generate environment variables file** by running:
   ```bash
    dart run build_runner build --delete-conflicting-outputs
   ```
4. **Run the application** using the command:
   ```bash
    flutter run --dart-define-from-file=.env
   ```

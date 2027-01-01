Privacy Policy
- e1547 communicates with the e621 servers to retrieve and send user information, and with GitHub to check for updates and retrieve the donor list.
- e1547 will have access to the user information handed to it by the e621 servers with full user authentication.
- e1547 stores user information, including but not limited to username and api key, on the user's device.
- e1547 does not share user information with any other parties except the above mentioned.
- database exports are stripped of saved logins unless the export explicitly carries them inside an encrypted file; importing a database removes saved logins unless the file was encrypted and the user chooses to restore them, and warns about accounts on unexpected hosts.
- database exports can optionally be password-protected with AES-256-GCM; the password derives the export key and is never stored, and importing an encrypted export asks for the password again.
- the app database is excluded from Android cloud backups; on iOS the app marks the database files with the system's backup-exclusion attribute, which iOS applies as guidance when it next backs the device up.
- when on-demand translation is enabled, the text being translated is sent to the user-selected translation engine endpoint (along with any API key configured for that endpoint); trusting that endpoint is the user's decision.

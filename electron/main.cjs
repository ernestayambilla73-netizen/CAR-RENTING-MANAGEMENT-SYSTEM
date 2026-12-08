const { app, BrowserWindow, shell, Menu } = require("electron");

const APP_URL = "https://car-renting-management-system-bcwfo2krk.vercel.app";

function createWindow() {
  const win = new BrowserWindow({
    width: 1440,
    height: 920,
    minWidth: 980,
    minHeight: 680,
    show: false,
    backgroundColor: "#f7f9fc",
    autoHideMenuBar: true,
    title: "Drivewise",
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true
    }
  });

  win.once("ready-to-show", () => win.show());
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith("https://") || url.startsWith("mailto:")) shell.openExternal(url);
    return { action: "deny" };
  });
  win.loadURL(APP_URL);
  win.on("page-title-updated", (event) => {
    event.preventDefault();
    win.setTitle("Drivewise | Vehicle Rental Management");
  });
}

app.whenReady().then(() => {
  Menu.setApplicationMenu(null);
  createWindow();
  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});

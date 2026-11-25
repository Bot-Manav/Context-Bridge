'use strict';

const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('contextBridgeApi', {
  getAppInfo: () => ipcRenderer.invoke('app:info'),
  getDataDirectory: () => ipcRenderer.invoke('app:data-directory'),
  openDataFolder: () => ipcRenderer.invoke('app:open-data-folder'),
  openExternal: (url) => ipcRenderer.invoke('app:open-external', url),
  openClaude: () => ipcRenderer.invoke('claude:open'),
  newClaudeChat: () => ipcRenderer.invoke('claude:new-chat'),
  captureClaude: () => ipcRenderer.invoke('claude:capture'),
  getSettings: () => ipcRenderer.invoke('settings:get'),
  saveSettings: (settings) => ipcRenderer.invoke('settings:save', settings),
  clearKey: (provider) => ipcRenderer.invoke('settings:clear-key', provider),
  aiComplete: (request) => ipcRenderer.invoke('ai:complete', request),
  listSessions: () => ipcRenderer.invoke('sessions:list'),
  saveSession: (session) => ipcRenderer.invoke('sessions:save', session),
  exportSession: (payload) => ipcRenderer.invoke('sessions:export', payload),
  writeClipboard: (text) => ipcRenderer.invoke('clipboard:write', text)
});

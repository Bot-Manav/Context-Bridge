'use strict';

// This content script is intentionally passive. It reads the rendered chat DOM
// only after the user clicks "Capture current Claude chat" in the extension.
(() => {
  if (globalThis.__claudeContextBridgeInstalled) return;
  globalThis.__claudeContextBridgeInstalled = true;

  const CANDIDATE_SELECTOR = [
    '[data-testid="user-message"]',
    '[data-testid="assistant-message"]',
    '[data-message-author-role]',
    '[data-testid*="message-content"]',
    '.font-user-message'
  ].join(',');

  function normalizeText(value) {
    return String(value || '')
      .replace(/\u00a0/g, ' ')
      .replace(/[ \t]+\n/g, '\n')
      .replace(/\n{3,}/g, '\n\n')
      .trim();
  }

  function isVisible(element) {
    if (!(element instanceof HTMLElement)) return false;
    const style = window.getComputedStyle(element);
    return style.display !== 'none' && style.visibility !== 'hidden' && element.getClientRects().length > 0;
  }

  function getRole(element) {
    let node = element;
    for (let depth = 0; node && depth < 5; depth += 1, node = node.parentElement) {
      const explicit = (node.getAttribute('data-message-author-role') || '').toLowerCase();
      if (explicit === 'user' || explicit === 'assistant') return explicit;

      const testId = (node.getAttribute('data-testid') || '').toLowerCase();
      if (testId.includes('user-message') || testId.includes('human-message')) return 'user';
      if (testId.includes('assistant-message') || testId.includes('claude-message')) return 'assistant';

      const className = typeof node.className === 'string' ? node.className.toLowerCase() : '';
      if (className.includes('font-user-message')) return 'user';
    }
    return null;
  }

  function extractNodeText(element) {
    const clone = element.cloneNode(true);
    clone.querySelectorAll([
      'button',
      '[role="toolbar"]',
      '[aria-label]',
      'svg',
      'textarea',
      'input',
      '[data-testid*="action"]',
      '[data-testid*="feedback"]'
    ].join(',')).forEach((node) => node.remove());
    return normalizeText(clone.innerText || clone.textContent || '');
  }

  function extractConversation() {
    const candidates = Array.from(document.querySelectorAll(CANDIDATE_SELECTOR));
    const messages = [];
    const seen = new Set();

    for (const element of candidates) {
      if (!isVisible(element)) continue;
      const role = getRole(element);
      if (!role) continue;

      const content = extractNodeText(element);
      if (!content || content.length < 1) continue;
      const key = `${role}\u0000${content}`;
      if (seen.has(key)) continue;

      // Skip a wrapper when it merely contains another detected message node
      // of the same role. This reduces duplicate nested DOM captures.
      const nestedSameRole = Array.from(element.querySelectorAll(CANDIDATE_SELECTOR))
        .some((child) => getRole(child) === role && extractNodeText(child) === content);
      if (nestedSameRole) continue;

      seen.add(key);
      messages.push({ role, content });
    }

    return {
      ok: messages.length > 0,
      messages,
      pageTitle: document.title || 'Claude conversation',
      pageUrl: `${location.origin}${location.pathname}`,
      capturedAt: new Date().toISOString(),
      messageCount: messages.length
    };
  }

  chrome.runtime.onMessage.addListener((message, _sender, sendResponse) => {
    if (message?.type !== 'CCB_CAPTURE_VISIBLE_CONVERSATION') return false;
    try {
      sendResponse(extractConversation());
    } catch (error) {
      sendResponse({ ok: false, error: error?.message || 'Could not read the conversation.' });
    }
    return false;
  });
})();

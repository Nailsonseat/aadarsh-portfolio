/*
 * Standalone runtime for the wireframe boards in this folder.
 *
 * Each *.dc.html board is a template: markup inside <x-dc> with {{holes}},
 * <sc-for> / <sc-if> blocks and a `class Component extends DCLogic` script.
 * On the design canvas the canvas runtime renders them. This file does the
 * same job when a board is opened straight from the repo, using React 18
 * from cdnjs, so scroll effects, toggles, filters and animations all work.
 *
 * Supported: {{path.to.value}} and literal holes, whole-value holes in
 * attributes (handlers, lists, booleans), mixed text holes, <sc-for list as>,
 * <sc-if value>, <helmet> (moved into <head>), React class lifecycle,
 * setState and this.props (defaults come from `??` fallbacks in the board).
 */
(function () {
  'use strict';

  var REACT = 'https://cdnjs.cloudflare.com/ajax/libs/react/18.3.1/umd/react.production.min.js';
  var REACT_DOM = 'https://cdnjs.cloudflare.com/ajax/libs/react-dom/18.3.1/umd/react-dom.production.min.js';

  // Hide the raw template until it has been rendered.
  var hide = document.createElement('style');
  hide.textContent = 'x-dc{display:none !important}';
  document.head.appendChild(hide);

  function loadScript(src) {
    return new Promise(function (resolve, reject) {
      var s = document.createElement('script');
      s.src = src;
      s.crossOrigin = 'anonymous';
      s.onload = resolve;
      s.onerror = function () { reject(new Error('Could not load ' + src)); };
      document.head.appendChild(s);
    });
  }

  // ---------- template tree ----------

  var NO_WHITESPACE_TEXT = { table: 1, thead: 1, tbody: 1, tfoot: 1, tr: 1, ol: 1, ul: 1, dl: 1, svg: 1, g: 1 };

  function toTree(node, parentName) {
    if (node.nodeType === 3) {
      var text = node.nodeValue;
      if (!/\S/.test(text) && NO_WHITESPACE_TEXT[parentName]) return null;
      return { text: text };
    }
    if (node.nodeType !== 1) return null;
    var name = node.localName;
    var attrs = [];
    for (var i = 0; i < node.attributes.length; i++) {
      attrs.push([node.attributes[i].name, node.attributes[i].value]);
    }
    var children = [];
    for (var c = node.firstChild; c; c = c.nextSibling) {
      var t = toTree(c, name);
      if (t) children.push(t);
    }
    return { name: name, attrs: attrs, children: children, svg: node.namespaceURI === 'http://www.w3.org/2000/svg' };
  }

  // ---------- holes ----------

  var HOLE = /\{\{\s*([^}]+?)\s*\}\}/g;
  var WHOLE = /^\s*\{\{\s*([^}]+?)\s*\}\}\s*$/;

  function lookup(expr, scope) {
    if (expr === 'true') return true;
    if (expr === 'false') return false;
    if (expr === 'null') return null;
    if (/^-?\d+(\.\d+)?$/.test(expr)) return Number(expr);
    if (/^(['"]).*\1$/.test(expr)) return expr.slice(1, -1);
    var parts = expr.split('.');
    var v = scope;
    for (var i = 0; i < parts.length; i++) {
      if (v === null || v === undefined) return undefined;
      v = v[parts[i]];
    }
    return v;
  }

  function interpolate(str, scope) {
    return str.replace(HOLE, function (_, expr) {
      var v = lookup(expr, scope);
      return v === undefined || v === null ? '' : String(v);
    });
  }

  function resolve(str, scope) {
    var m = WHOLE.exec(str);
    if (m) return lookup(m[1], scope);
    return interpolate(str, scope);
  }

  // ---------- attributes ----------

  function camel(s) {
    return s.replace(/^-(webkit|moz|ms)-/, function (_, p) { return p.charAt(0).toUpperCase() + p.slice(1) + '-'; })
      .replace(/-([a-z])/g, function (_, ch) { return ch.toUpperCase(); });
  }

  function parseStyle(css) {
    var out = {};
    var depth = 0, start = 0;
    var decls = [];
    for (var i = 0; i < css.length; i++) {
      var ch = css.charAt(i);
      if (ch === '(') depth++;
      else if (ch === ')') depth--;
      else if (ch === ';' && depth === 0) { decls.push(css.slice(start, i)); start = i + 1; }
    }
    decls.push(css.slice(start));
    decls.forEach(function (d) {
      var idx = d.indexOf(':');
      if (idx < 0) return;
      var prop = d.slice(0, idx).trim();
      var val = d.slice(idx + 1).trim();
      if (!prop) return;
      out[prop.indexOf('--') === 0 ? prop : camel(prop)] = val;
    });
    return out;
  }

  var EVENTS = {
    onclick: 'onClick', onchange: 'onChange', oninput: 'onInput', onmousemove: 'onMouseMove',
    onmouseleave: 'onMouseLeave', onmouseenter: 'onMouseEnter', onkeydown: 'onKeyDown',
    onfocus: 'onFocus', onblur: 'onBlur', onsubmit: 'onSubmit', onscroll: 'onScroll'
  };
  var RENAME = { 'class': 'className', 'for': 'htmlFor', tabindex: 'tabIndex', readonly: 'readOnly', maxlength: 'maxLength', colspan: 'colSpan', rowspan: 'rowSpan', autocomplete: 'autoComplete' };

  function buildProps(node, scope, key) {
    var props = { key: key };
    node.attrs.forEach(function (a) {
      var name = a[0], raw = a[1];
      if (name.indexOf('hint-') === 0) return;
      var value = resolve(raw, scope);
      if (EVENTS[name]) { if (typeof value === 'function') props[EVENTS[name]] = value; return; }
      if (name === 'style') { props.style = parseStyle(typeof value === 'string' ? value : String(value)); return; }
      if (RENAME[name]) { props[RENAME[name]] = value; return; }
      if (node.svg && name.indexOf('-') > 0 && name.indexOf('data-') !== 0 && name.indexOf('aria-') !== 0) { props[camel(name)] = value; return; }
      if (typeof value === 'boolean' && name.indexOf('aria-') === 0) value = String(value);
      props[name] = value;
    });
    return props;
  }

  // ---------- render ----------

  function renderList(nodes, scope, prefix) {
    var out = [];
    nodes.forEach(function (n, i) {
      var r = renderNode(n, scope, prefix + '.' + i);
      if (r === null || r === undefined) return;
      if (Array.isArray(r)) out.push.apply(out, r); else out.push(r);
    });
    return out;
  }

  function attr(node, name) {
    for (var i = 0; i < node.attrs.length; i++) if (node.attrs[i][0] === name) return node.attrs[i][1];
    return null;
  }

  function renderNode(node, scope, key) {
    var React = window.React;
    if (node.text !== undefined) {
      if (node.text.indexOf('{{') < 0) return node.text;
      var whole = WHOLE.exec(node.text);
      if (whole) {
        var v = lookup(whole[1], scope);
        return v === undefined || v === null ? '' : String(v);
      }
      return interpolate(node.text, scope);
    }
    if (node.name === 'helmet') return null;
    if (node.name === 'sc-if') {
      var cond = resolve(attr(node, 'value') || '', scope);
      if (!cond) return null;
      return React.createElement(React.Fragment, { key: key }, renderList(node.children, scope, key));
    }
    if (node.name === 'sc-for') {
      var list = resolve(attr(node, 'list') || '', scope) || [];
      var as = attr(node, 'as') || 'item';
      return React.createElement(React.Fragment, { key: key }, list.map(function (item, idx) {
        var inner = Object.create(scope);
        inner[as] = item;
        inner.$index = idx;
        return React.createElement(React.Fragment, { key: key + ':' + idx }, renderList(node.children, inner, key + ':' + idx));
      }));
    }
    var props = buildProps(node, scope, key);
    var kids = renderList(node.children, scope, key);
    if (node.name === 'textarea' || node.name === 'input') return React.createElement(node.name, props);
    return React.createElement.apply(null, [node.name, props].concat(kids));
  }

  // ---------- boot ----------

  function boot() {
    var host = document.querySelector('x-dc');
    var scriptEl = document.querySelector('script[data-dc-script]');
    if (!host) return;

    // Helmet: fonts and styles go into <head>.
    var helmet = host.querySelector('helmet');
    if (helmet) {
      Array.prototype.slice.call(helmet.children).forEach(function (el) {
        var copy = document.createElement(el.localName);
        for (var i = 0; i < el.attributes.length; i++) copy.setAttribute(el.attributes[i].name, el.attributes[i].value);
        copy.textContent = el.textContent;
        document.head.appendChild(copy);
      });
    }

    var tree = [];
    for (var c = host.firstChild; c; c = c.nextSibling) {
      var t = toTree(c, 'x-dc');
      if (t) tree.push(t);
    }

    var React = window.React;
    // Boards declare `class Component extends DCLogic`: a React class component
    // whose render() fills the template from renderVals().
    var DCLogic = class extends React.Component {
      constructor(props) { super(props); this.state = {}; }
      renderVals() { return {}; }
      render() {
        var vals = this.renderVals() || {};
        return React.createElement(React.Fragment, null, renderList(tree, vals, 'r'));
      }
    };
    var Component = scriptEl
      ? new Function('DCLogic', 'React', scriptEl.textContent + '\n;return Component;')(DCLogic, React)
      : DCLogic;

    var mount = document.createElement('div');
    mount.id = 'dc-root';
    host.parentNode.insertBefore(mount, host);
    host.parentNode.removeChild(host);
    window.ReactDOM.createRoot(mount).render(React.createElement(Component, {}));
  }

  function start() {
    loadScript(REACT)
      .then(function () { return loadScript(REACT_DOM); })
      .then(boot)
      .catch(function (err) {
        hide.textContent = '';
        console.error(err);
        var note = document.createElement('p');
        note.textContent = 'This board needs an internet connection to load React and fonts. ' + err.message;
        note.style.cssText = 'font:14px system-ui;padding:16px;background:#FDE5DF;margin:0';
        document.body.insertBefore(note, document.body.firstChild);
      });
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();

import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

// In a Next.js project, the actual root element rendering and
// application bootstrapping are handled internally by Next.js.
// This file serves as a placeholder to meet the structural requirement.
const rootElement = document.getElementById('root');
if (!rootElement) {
  throw new Error("Could not find root element to mount to");
}

const root = ReactDOM.createRoot(rootElement);
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
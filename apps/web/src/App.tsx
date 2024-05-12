import React from "react";
import { RouterProvider } from "react-router-dom";
import Navbar from "./components/Navbar";
import Wallet from "./components/Wallet";
import { router } from "./routes/router";

export default function App() {
  return (
    <div style={{ fontFamily: "system-ui", padding: 16 }}>
      <Navbar />
      <div style={{ display: "flex", alignItems: "center" }}>
        <h1 style={{ marginRight: 12 }}>EclipseTip</h1>
        <Wallet />
      </div>
      <RouterProvider router={router} />
    </div>
  );
}

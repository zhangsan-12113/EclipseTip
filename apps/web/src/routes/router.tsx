import Claim from "../pages/Claim";
import React from 'react';
import { createBrowserRouter } from 'react-router-dom';
import Home from '../pages/Home';
import Create from '../pages/Create';

export const router = createBrowserRouter([
  { path: '/', element: <Home /> },
  { path: '/create', element: <Create /> },
  { path: "/claim", element: <Claim /> },
]);

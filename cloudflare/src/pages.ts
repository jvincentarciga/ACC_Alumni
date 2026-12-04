import type { Env } from "./types";

interface Announcement {
  id: number;
  title: string;
  body: string;
  category: string;
  created_at: string;
}

interface Event {
  id: number;
  title: string;
  description: string;
  category: string;
  start_date: string;
  end_date: string | null;
  start_time: string | null;
  location: string | null;
  rsvp_enabled: number;
}

const pageSize = 9;
const announcementCategories: Record<string, string> = {
  achievement: "Alumni Achievement",
  events: "Event Notice",
  general: "General",
};

function escapeHtml(value: unknown): string {
  return String(value ?? "").replace(/[&<>"']/g, (character) => {
    const entities: Record<string, string> = {
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;",
    };
    return entities[character]!;
  });
}

function formatDate(value: string): string {
  const [year, month, day] = value.slice(0, 10).split("-").map(Number);
  if (!year || !month || !day) {
    return escapeHtml(value);
  }

  return new Intl.DateTimeFormat("en", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(Date.UTC(year, month - 1, day)));
}

function manilaToday(): string {
  return new Date(Date.now() + 8 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

function truncate(value: string, limit: number): string {
  const text = value.trim();
  if (text.length <= limit) {
    return text;
  }

  return `${text.slice(0, limit).trimEnd()}…`;
}

function paragraphs(value: string): string {
  return value
    .split(/\r?\n\s*\r?\n/)
    .map((paragraph) => `<p>${escapeHtml(paragraph).replace(/\r?\n/g, "<br>")}</p>`)
    .join("");
}

function layout(title: string, activeNav: string, content: string): string {
  const nav = [
    ["home", "/index.php", "Home"],
    ["about", "/about.php", "About ACC"],
    ["announcements", "/announcements.php", "Announcements"],
    ["events", "/events.php", "Events"],
  ] as const;

  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="Official alumni records portal of Aklan Catholic College.">
  <title>${escapeHtml(title)} · ACC Alumni</title>
  <link rel="icon" type="image/jpeg" href="/assets/img/acc-logo.jpg">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Urbanist:ital,wght@0,300..900;1,300..900&display=swap">
  <link rel="stylesheet" href="/assets/css/style.css">
</head>
<body>
<a class="skip-link" href="#main">Skip to main content</a>
<div class="topbar"><div class="container topbar-inner">
  <span>GM Reyes Street, Kalibo, Aklan</span>
  <span class="topbar-links"><a href="mailto:alumniacc6@gmail.com">alumniacc6@gmail.com</a><span class="dot"></span><span>Mon–Fri, 8:00 AM – 5:00 PM</span></span>
</div></div>
<header class="site-header"><div class="container header-inner">
  <a class="brand" href="/index.php">
    <img src="/assets/img/acc-logo.jpg" alt="" width="46" height="51">
    <span class="brand-text"><strong>Aklan Catholic College</strong><small>Alumni Management System</small></span>
  </a>
  <nav class="main-nav" id="mainNav" data-nav>${nav.map(([key, href, label]) =>
    `<a class="${key === activeNav ? "active" : ""}" href="${href}">${label}</a>`,
  ).join("")}</nav>
</div></header>
<main id="main">${content}</main>
<footer class="site-footer">
  <div class="container footer-grid">
    <div class="footer-brand">
      <div class="footer-brand-row"><img src="/assets/img/acc-logo.jpg" alt="" width="42" height="47"><div><strong>Aklan Catholic College</strong><span>Alumni Management System</span></div></div>
      <p>One home for the records of ACC graduates from Kindergarten to Postgraduate. Keep your information current and stay connected with your alma mater.</p>
    </div>
    <div><h3>Quick Links</h3><ul class="footer-links">
      <li><a href="/about.php">About ACC</a></li><li><a href="/announcements.php">Announcements</a></li><li><a href="/events.php">Events</a></li>
    </ul></div>
    <div><h3>Contact the School</h3><ul class="footer-contact">
      <li>GM Reyes Street, Kalibo, Aklan, Philippines</li><li><a href="mailto:alumniacc6@gmail.com">alumniacc6@gmail.com</a></li><li>Office of Student Affairs</li>
    </ul></div>
  </div>
  <div class="footer-bottom"><div class="container">
    <span>&copy; ${new Date().getUTCFullYear()} Aklan Catholic College. All rights reserved.</span>
    <span>Alumni records are handled in line with the Data Privacy Act of 2012.</span>
  </div></div>
</footer>
<script src="/assets/js/app.js"></script>
</body>
</html>`;
}

function htmlResponse(content: string, status = 200): Response {
  return new Response(content, {
    status,
    headers: {
      "Cache-Control": "no-store",
      "Content-Type": "text/html; charset=utf-8",
      "X-Content-Type-Options": "nosniff",
      "X-Frame-Options": "SAMEORIGIN",
      "Referrer-Policy": "strict-origin-when-cross-origin",
    },
  });
}

function pageHero(title: string, description: string, section: string): string {
  return `<section class="page-hero"><div class="container">
    <nav class="breadcrumb" aria-label="Breadcrumb"><a href="/index.php">Home</a><span>/</span><span>${escapeHtml(section)}</span></nav>
    <h1>${escapeHtml(title)}</h1><p>${escapeHtml(description)}</p>
  </div></section>`;
}

function announcementCard(item: Announcement): string {
  const category = item.category === "General"
    ? ""
    : `<span class="badge announcement-category ${item.category === "Alumni Achievement" ? "badge-gold" : "badge-brand"}">${escapeHtml(item.category)}</span>`;
  const date = formatDate(item.created_at);
  const day = escapeHtml(item.created_at.slice(8, 10));
  const month = new Intl.DateTimeFormat("en", { month: "short", timeZone: "UTC" })
    .format(new Date(`${item.created_at.slice(0, 10)}T00:00:00Z`));

  return `<article class="announcement-item"><div class="announcement-date">
      <strong>${day}</strong><span>${escapeHtml(month)} ${escapeHtml(item.created_at.slice(0, 4))}</span>
    </div><div class="announcement-content">${category}
      <h3><a href="/announcement.php?id=${item.id}">${escapeHtml(item.title)}</a></h3>
      <p>${escapeHtml(truncate(item.body, 190))}</p>
      <div class="announcement-meta"><span>${date}</span><span class="dot"></span><a class="link-arrow" href="/announcement.php?id=${item.id}">Read announcement</a></div>
    </div></article>`;
}

function eventCard(item: Event): string {
  const date = formatDate(item.start_date);
  const time = item.start_time
    ? `<span>${escapeHtml(item.start_time.slice(0, 5))}</span>`
    : "";
  const location = item.location ? `<span>${escapeHtml(item.location)}</span>` : "";
  const categoryClass = item.category === "Alumni Event" ? "badge-brand" : "badge-gold";

  return `<article class="event-card"><a class="event-thumb" href="/event.php?id=${item.id}" aria-label="${escapeHtml(item.title)}">
      <span class="thumb-mark">ACC</span><span class="event-date-chip"><strong>${escapeHtml(item.start_date.slice(8, 10))}</strong><span>${escapeHtml(item.start_date.slice(5, 7))}</span></span>
    </a><div class="event-card-body">
      <span class="badge ${categoryClass}">${escapeHtml(item.category)}</span>
      <h3><a href="/event.php?id=${item.id}">${escapeHtml(item.title)}</a></h3>
      <p>${escapeHtml(truncate(item.description, 120))}</p>
      <div class="event-meta"><span>${date}</span>${time}${location}</div>
      <div class="event-card-foot"><span class="small muted">${item.start_date < manilaToday() ? "Past event" : "Upcoming"}</span><a class="btn btn-ghost btn-sm" href="/event.php?id=${item.id}">View details</a></div>
    </div></article>`;
}

function emptyState(mark: string, title: string, description: string): string {
  return `<div class="empty-state"><div class="empty-mark">${escapeHtml(mark)}</div><h3>${escapeHtml(title)}</h3><p>${escapeHtml(description)}</p></div>`;
}

function pagination(path: string, page: number, total: number, query: URLSearchParams): string {
  const pages = Math.ceil(total / pageSize);
  if (pages <= 1) {
    return "";
  }

  const link = (nextPage: number, label: string, disabled: boolean) => {
    const params = new URLSearchParams(query);
    params.set("page", String(nextPage));
    return disabled
      ? `<span class="btn btn-ghost btn-sm" aria-disabled="true">${label}</span>`
      : `<a class="btn btn-ghost btn-sm" href="${path}?${params.toString()}">${label}</a>`;
  };

  return `<nav aria-label="Pagination" style="display:flex;justify-content:center;gap:.5rem;">
    ${link(page - 1, "Previous", page <= 1)}<span class="muted small" style="align-self:center;">Page ${page} of ${pages}</span>${link(page + 1, "Next", page >= pages)}
  </nav>`;
}

async function homePage(env: Env): Promise<Response> {
  const [recordCount, peopleCount, eventCount, announcements, events] = await Promise.all([
    env.DB.prepare("SELECT COUNT(*) AS total FROM alumni").first<{ total: number }>(),
    env.DB.prepare("SELECT COUNT(DISTINCT email) AS total FROM alumni").first<{ total: number }>(),
    env.DB.prepare("SELECT COUNT(*) AS total FROM events WHERE is_published = 1 AND start_date >= date('now', '+8 hours')").first<{ total: number }>(),
    env.DB.prepare("SELECT id, title, body, category, created_at FROM announcements WHERE is_published = 1 ORDER BY created_at DESC LIMIT 3").all<Announcement>(),
    env.DB.prepare("SELECT id, title, description, category, start_date, end_date, start_time, location, rsvp_enabled FROM events WHERE is_published = 1 AND start_date >= date('now', '+8 hours') ORDER BY start_date ASC LIMIT 3").all<Event>(),
  ]);
  const latestAnnouncements = announcements.results ?? [];
  let upcomingEvents = events.results ?? [];
  if (upcomingEvents.length === 0) {
    const past = await env.DB.prepare("SELECT id, title, description, category, start_date, end_date, start_time, location, rsvp_enabled FROM events WHERE is_published = 1 ORDER BY start_date DESC LIMIT 3").all<Event>();
    upcomingEvents = past.results ?? [];
  }

  const content = `<section class="hero"><div class="container hero-inner"><div class="hero-copy">
    <span class="eyebrow">Aklan Catholic College · Alumni Affairs</span><h1>Your ACC story <em>continues here.</em></h1>
    <p class="hero-lead">One verified profile for every ACC graduate, from Kindergarten to Postgraduate. Register once, keep your records current, and stay connected with your alma mater.</p>
  </div></div><div class="hero-stats">
    <div class="hero-stat"><strong>${escapeHtml(Number(recordCount?.total ?? 0).toLocaleString())}</strong><span>Alumni records</span></div>
    <div class="hero-stat"><strong>${escapeHtml(Number(peopleCount?.total ?? 0).toLocaleString())}</strong><span>Registered alumni</span></div>
    <div class="hero-stat"><strong>5</strong><span>Education levels</span></div>
  </div></section>
  <section class="section section-white"><div class="container"><div class="section-head"><div><span class="eyebrow">From the alumni office</span><h2>Latest announcements</h2></div><a class="btn btn-ghost" href="/announcements.php">View all announcements</a></div>
    ${latestAnnouncements.length ? `<div class="announcement-list">${latestAnnouncements.map(announcementCard).join("")}</div>` : emptyState("A", "No announcements yet", "Official announcements from the alumni office will appear here.")}
  </div></section>
  <section class="section"><div class="container"><div class="section-head"><div><span class="eyebrow">Mark your calendar</span><h2>Upcoming events</h2><p>${escapeHtml(Number(eventCount?.total ?? 0).toLocaleString())} upcoming event${eventCount?.total === 1 ? "" : "s"} posted by the school.</p></div><a class="btn btn-ghost" href="/events.php">View all events</a></div>
    ${upcomingEvents.length ? `<div class="grid-3">${upcomingEvents.map(eventCard).join("")}</div>` : emptyState("E", "No events posted yet", "Homecomings, career talks and other alumni activities will be listed here.")}
  </div></section>
  <section class="section section-white"><div class="container"><div class="section-head"><div><span class="eyebrow">Built for our graduates</span><h2>Everything about your ACC journey in one place</h2><p>The system replaces scattered paper lists with one searchable, secure record managed by the school and kept current by you.</p></div></div>
    <div class="grid-4">
      <div class="feature-card"><div class="feature-icon">01</div><h3>One profile, every level</h3><p>Keep your ACC education records connected in one place.</p></div>
      <div class="feature-card"><div class="feature-icon">02</div><h3>Keep it current</h3><p>Update your contact, education and employment information.</p></div>
      <div class="feature-card"><div class="feature-icon">03</div><h3>A direct line to ACC</h3><p>Stay in touch with the alumni office and your alma mater.</p></div>
      <div class="feature-card"><div class="feature-icon">04</div><h3>News and events</h3><p>Read official announcements and find upcoming activities.</p></div>
    </div>
  </div></section>`;

  return htmlResponse(layout("Home", "home", content));
}

function aboutPage(): Response {
  const content = `${pageHero("About Aklan Catholic College", "A Catholic institution in Kalibo, Aklan, forming learners from Kindergarten through College and walking with its graduates long after commencement.", "About ACC")}
  <section class="page-section"><div class="container about-split"><div>
    <span class="eyebrow">The college</span><h2>Faith, service and excellence</h2>
    <p>Aklan Catholic College serves the people of Aklan through its Basic Education and Higher Education programs. Its mission is to form men and women who are competent in their fields, grounded in Christian values, and committed to serving their communities.</p>
    <p>Because ACC educates learners at several levels, one graduate may hold records in Kindergarten, Elementary, High School, Junior High School, Senior High School and College. The Alumni Management System brings these records together and gives graduates a way to review and correct their information.</p>
  </div><div class="about-visual"><img src="/assets/img/acc-logo.jpg" alt=""><blockquote>“The school keeps the record; the alumnus keeps the story current.”</blockquote><div class="about-caption">GM Reyes Street, Kalibo, Aklan</div></div></div></section>
  <section class="section section-white"><div class="container"><div class="section-head"><div><span class="eyebrow">One directory</span><h2>Education records, one alumni community</h2><p>Each level completed at ACC can be maintained as part of one graduate profile.</p></div></div>
    <div class="grid-3">
      <div class="feature-card"><span class="badge badge-pink">Basic Education</span><h3 class="mt-2">Kindergarten</h3><p>Kinder 1 and Kinder 2 completers.</p></div>
      <div class="feature-card"><span class="badge badge-blue">Basic Education</span><h3 class="mt-2">Elementary</h3><p>Grade 6 graduates.</p></div>
      <div class="feature-card"><span class="badge badge-muted">Basic Education</span><h3 class="mt-2">High School</h3><p>Secondary school graduates.</p></div>
      <div class="feature-card"><span class="badge badge-teal">Basic Education</span><h3 class="mt-2">Junior High School</h3><p>Grade 10 completers.</p></div>
      <div class="feature-card"><span class="badge badge-gold">Basic Education</span><h3 class="mt-2">Senior High School</h3><p>Grade 12 graduates.</p></div>
      <div class="feature-card"><span class="badge badge-brand">Higher Education</span><h3 class="mt-2">College</h3><p>Degree completers and graduates.</p></div>
    </div>
  </div></section>`;

  return htmlResponse(layout("About ACC", "about", content));
}

async function announcementsPage(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  const filter = url.searchParams.get("type") ?? "";
  const category = announcementCategories[filter];
  const page = Math.max(1, Math.min(10000, Number.parseInt(url.searchParams.get("page") ?? "1", 10) || 1));
  const countQuery = category
    ? env.DB.prepare("SELECT COUNT(*) AS total FROM announcements WHERE is_published = 1 AND category = ?").bind(category)
    : env.DB.prepare("SELECT COUNT(*) AS total FROM announcements WHERE is_published = 1");
  const rowsQuery = category
    ? env.DB.prepare("SELECT id, title, body, category, created_at FROM announcements WHERE is_published = 1 AND category = ? ORDER BY created_at DESC LIMIT ? OFFSET ?").bind(category, pageSize, (page - 1) * pageSize)
    : env.DB.prepare("SELECT id, title, body, category, created_at FROM announcements WHERE is_published = 1 ORDER BY created_at DESC LIMIT ? OFFSET ?").bind(pageSize, (page - 1) * pageSize);
  const [count, rows] = await Promise.all([
    countQuery.first<{ total: number }>(),
    rowsQuery.all<Announcement>(),
  ]);
  const total = Number(count?.total ?? 0);
  const items = rows.results ?? [];
  const query = new URLSearchParams();
  if (filter) query.set("type", filter);
  const tabs = [
    ["", "All"],
    ["achievement", "Alumni achievements"],
    ["events", "Event notices"],
    ["general", "General"],
  ].map(([value, label]) =>
    `<a class="${filter === value ? "active" : ""}" href="/announcements.php${value ? `?type=${value}` : ""}">${label}</a>`,
  ).join("");
  const listing = items.length
    ? `<div class="announcement-list">${items.map(announcementCard).join("")}</div><div class="mt-3">${pagination("/announcements.php", page, total, query)}</div>`
    : emptyState("A", "No announcements yet", "Please check back soon. Official announcements from the alumni office will appear here.");
  const content = `${pageHero("Announcements", "Official updates from the Aklan Catholic College alumni office.", "Announcements")}
  <section class="page-section"><div class="container"><div class="page-toolbar"><span class="muted small">${escapeHtml(total.toLocaleString())} published announcement${total === 1 ? "" : "s"}</span><a class="btn btn-ghost btn-sm" href="/events.php">Browse events</a></div>
    <div class="tab-links mb-2">${tabs}</div>${listing}
  </div></section>`;
  return htmlResponse(layout("Announcements", "announcements", content));
}

async function eventsPage(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  const requestedShow = url.searchParams.get("show") ?? "upcoming";
  const show = ["upcoming", "past", "all"].includes(requestedShow) ? requestedShow : "upcoming";
  const page = Math.max(1, Math.min(10000, Number.parseInt(url.searchParams.get("page") ?? "1", 10) || 1));
  const condition = show === "upcoming"
    ? "is_published = 1 AND start_date >= date('now', '+8 hours')"
    : show === "past"
      ? "is_published = 1 AND start_date < date('now', '+8 hours')"
      : "is_published = 1";
  const order = show === "upcoming" ? "start_date ASC, start_time ASC" : "start_date DESC";
  const [count, rows] = await Promise.all([
    env.DB.prepare(`SELECT COUNT(*) AS total FROM events WHERE ${condition}`).first<{ total: number }>(),
    env.DB.prepare(`SELECT id, title, description, category, start_date, end_date, start_time, location, rsvp_enabled FROM events WHERE ${condition} ORDER BY ${order} LIMIT ? OFFSET ?`).bind(pageSize, (page - 1) * pageSize).all<Event>(),
  ]);
  const total = Number(count?.total ?? 0);
  const items = rows.results ?? [];
  const query = new URLSearchParams({ show });
  const tabs = ["upcoming", "past", "all"].map((value) =>
    `<a class="${show === value ? "active" : ""}" href="/events.php?show=${value}">${value[0]!.toUpperCase()}${value.slice(1)}</a>`,
  ).join("");
  const listing = items.length
    ? `<div class="grid-3">${items.map(eventCard).join("")}</div><div class="mt-3">${pagination("/events.php", page, total, query)}</div>`
    : emptyState("E", `No ${show === "all" ? "" : show} events to show`, "The alumni office has not posted any matching events yet. Please check back soon.");
  const content = `${pageHero("Alumni and school events", "Homecomings, career talks and other activities that bring the ACC community together.", "Events")}
  <section class="page-section"><div class="container"><div class="page-toolbar"><div class="tab-links" role="navigation" aria-label="Event filter">${tabs}</div><span class="muted small">${escapeHtml(total.toLocaleString())} event${total === 1 ? "" : "s"}</span></div>${listing}</div></section>`;
  return htmlResponse(layout("Events", "events", content));
}

async function announcementDetail(request: Request, env: Env): Promise<Response> {
  const id = Number.parseInt(new URL(request.url).searchParams.get("id") ?? "0", 10);
  if (!Number.isSafeInteger(id) || id < 1) {
    return htmlResponse(layout("Announcement not found", "announcements", emptyState("404", "Announcement not found", "The announcement may have been unpublished or removed.")), 404);
  }
  const announcement = await env.DB.prepare("SELECT id, title, body, category, created_at FROM announcements WHERE id = ? AND is_published = 1").bind(id).first<Announcement>();
  if (!announcement) {
    return htmlResponse(layout("Announcement not found", "announcements", emptyState("404", "Announcement not found", "The announcement may have been unpublished or removed.")), 404);
  }

  const content = `${pageHero(announcement.title, `Posted ${formatDate(announcement.created_at)} by the ACC alumni office`, "Announcement")}
  <section class="page-section"><div class="container detail-layout"><article class="article-card"><div class="article-body">
    ${announcement.category !== "General" ? `<span class="badge announcement-category ${announcement.category === "Alumni Achievement" ? "badge-gold" : "badge-brand"}">${escapeHtml(announcement.category)}</span>` : ""}
    ${paragraphs(announcement.body)}
  </div><div class="card-foot" style="border-radius:0;"><a class="btn btn-ghost btn-sm" href="/announcements.php">&larr; All announcements</a></div></article>
  <aside class="article-side"><div class="side-card"><h3>Keep your record updated</h3><p>Contact the alumni office to review your personal information, education records and employment details.</p><a class="btn btn-outline btn-sm mt-2" href="mailto:alumniacc6@gmail.com">Contact the alumni office</a></div></aside></div></section>`;
  return htmlResponse(layout(announcement.title, "announcements", content));
}

async function eventDetail(request: Request, env: Env): Promise<Response> {
  const id = Number.parseInt(new URL(request.url).searchParams.get("id") ?? "0", 10);
  if (!Number.isSafeInteger(id) || id < 1) {
    return htmlResponse(layout("Event not found", "events", emptyState("404", "Event not found", "The event may have been unpublished or removed.")), 404);
  }
  const event = await env.DB.prepare("SELECT id, title, description, category, start_date, end_date, start_time, location, rsvp_enabled FROM events WHERE id = ? AND is_published = 1").bind(id).first<Event>();
  if (!event) {
    return htmlResponse(layout("Event not found", "events", emptyState("404", "Event not found", "The event may have been unpublished or removed.")), 404);
  }

  const dates = event.end_date && event.end_date !== event.start_date
    ? `${formatDate(event.start_date)} – ${formatDate(event.end_date)}`
    : formatDate(event.start_date);
  const content = `${pageHero(event.title, event.start_date < manilaToday() ? "This event has already taken place." : "Join us for this upcoming activity.", "Event")}
  <section class="page-section"><div class="container detail-layout"><article class="article-card"><div class="event-facts">
    <div class="info-item"><span class="info-label">Date</span><span class="info-value">${dates}</span></div>
    ${event.start_time ? `<div class="info-item"><span class="info-label">Time</span><span class="info-value">${escapeHtml(event.start_time.slice(0, 5))}</span></div>` : ""}
    <div class="info-item"><span class="info-label">Location</span><span class="info-value">${escapeHtml(event.location || "To be announced")}</span></div>
    <div class="info-item"><span class="info-label">Category</span><span class="info-value">${escapeHtml(event.category)}</span></div>
  </div><div class="article-body">${paragraphs(event.description)}</div>
  <div class="card-foot" style="border-radius:0;"><a class="btn btn-ghost btn-sm" href="/events.php">&larr; All events</a></div></article>
  <aside class="article-side"><div class="side-card"><h3>Stay connected</h3><p>Contact the alumni office for more information about events and activities.</p><a class="btn btn-outline btn-sm mt-2" href="mailto:alumniacc6@gmail.com">Contact the alumni office</a></div><div class="side-card"><h3>Announcements</h3><p>Read the latest official updates from the college.</p><a class="btn btn-outline btn-sm mt-2" href="/announcements.php">Read announcements</a></div></aside></div></section>`;
  return htmlResponse(layout(event.title, "events", content));
}

export async function renderPublicPage(request: Request, env: Env): Promise<Response | null> {
  const url = new URL(request.url);
  const route = url.pathname.replace(/\/+$/, "") || "/";

  if (["/", "/index.php"].includes(route)) {
    return request.method === "GET"
      ? homePage(env)
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  if (["/about.php", "/about"].includes(route)) {
    return request.method === "GET"
      ? aboutPage()
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  if (["/announcements.php", "/announcements"].includes(route)) {
    return request.method === "GET"
      ? announcementsPage(request, env)
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  if (["/events.php", "/events"].includes(route)) {
    return request.method === "GET"
      ? eventsPage(request, env)
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  if (route === "/announcement.php" || route === "/announcement") {
    return request.method === "GET"
      ? announcementDetail(request, env)
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  if (route === "/event.php" || route === "/event") {
    return request.method === "GET"
      ? eventDetail(request, env)
      : new Response("Method not allowed", { status: 405, headers: { Allow: "GET" } });
  }
  return null;
}

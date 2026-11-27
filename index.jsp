<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*,java.util.concurrent.ConcurrentHashMap,java.security.SecureRandom,java.security.MessageDigest,javax.crypto.spec.PBEKeySpec,javax.crypto.SecretKeyFactory" %>
<%!
  private static String escapeHtml(String value) {
    if (value == null) return "";
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
  }
  private static String randomSalt() throws Exception {
    byte[] bytes = new byte[16];
    new SecureRandom().nextBytes(bytes);
    StringBuilder result = new StringBuilder();
    for (byte b : bytes) result.append(String.format("%02x", b & 0xff));
    return result.toString();
  }
  private static String passwordHash(String password, String salt) throws Exception {
    PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt.getBytes("UTF-8"), 120000, 256);
    try {
      byte[] bytes = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
      StringBuilder result = new StringBuilder();
      for (byte b : bytes) result.append(String.format("%02x", b & 0xff));
      return result.toString();
    } finally { spec.clearPassword(); }
  }
  @SuppressWarnings("unchecked")
  private static Map<String, Map<String, String>> accountStore(javax.servlet.ServletContext app) {
    synchronized (app) {
      Map<String, Map<String, String>> accounts = (Map<String, Map<String, String>>) app.getAttribute("studentAccounts");
      if (accounts == null) {
        accounts = new ConcurrentHashMap<String, Map<String, String>>();
        app.setAttribute("studentAccounts", accounts);
      }
      return accounts;
    }
  }
%>
<%
  request.setCharacterEncoding("UTF-8");
  String formMode = "login";
  String message = "";
  String messageType = "success";
  String savedRoll = "";
  String action = request.getParameter("action");
  Map<String, Map<String, String>> accounts = accountStore(application);

  if ("logout".equals(action)) {
    session.invalidate();
    response.sendRedirect("index.jsp");
    return;
  }

  if ("signup".equals(action) || "login".equals(action)) {
    formMode = action;
    String rollInput = request.getParameter("rollno");
    String roll = rollInput == null ? "" : rollInput.trim().toLowerCase(Locale.ROOT);
    String password = request.getParameter("password");
    password = password == null ? "" : password;
    savedRoll = rollInput == null ? "" : rollInput.trim();

    if ("signup".equals(action)) {
      String name = request.getParameter("name");
      String course = request.getParameter("course");
      name = name == null ? "" : name.trim();
      String[] courses = {"MCA", "BCA", "MBA", "BBA", "M.Com", "B.Com", "M.Sc", "B.Sc", "M.Tech", "B.Tech"};
      boolean validCourse = false;
      if (course != null) for (String allowed : courses) if (allowed.equals(course)) validCourse = true;
      if (name.length() == 0 || roll.length() == 0 || password.length() < 6 || !validCourse || request.getParameter("agree") == null) {
        message = "Please complete all signup fields, choose a course, agree to the notice, and use a password with at least 6 characters.";
        messageType = "error";
      } else if (accounts.containsKey(roll)) {
        message = "That roll number already has an account. Try logging in.";
        messageType = "error";
      } else {
        String salt = randomSalt();
        Map<String, String> account = new ConcurrentHashMap<String, String>();
        account.put("roll", roll);
        account.put("name", name);
        account.put("course", course);
        account.put("salt", salt);
        account.put("passwordHash", passwordHash(password, salt));
        synchronized (accounts) {
          if (accounts.containsKey(roll)) {
            message = "That roll number already has an account. Try logging in.";
            messageType = "error";
          } else {
            accounts.put(roll, account);
            formMode = "login";
            message = "Account created. Log in with your roll number and password to continue.";
          }
        }
      }
    } else {
      Map<String, String> account = accounts.get(roll);
      if (account == null || password.length() == 0 || !MessageDigest.isEqual(passwordHash(password, account == null ? "" : account.get("salt")).getBytes("UTF-8"), (account == null ? "" : account.get("passwordHash")).getBytes("UTF-8"))) {
        message = "Roll number or password is incorrect. If you are new, create an account first.";
        messageType = "error";
      } else {
        session.setAttribute("studentRoll", roll);
        response.sendRedirect("feedback.jsp");
        return;
      }
    }
  }
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Student Login — Java Learning Portal</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@500;600;700&display=swap" rel="stylesheet">
  <style>
    :root{--paper:#fff9df;--sun:#ffe889;--ink:#171714;--muted:#68675e;--line:#ded9c5;--white:#fffef9;--green:#334f36}*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font-family:'DM Sans',sans-serif;min-height:100vh}.shell{max-width:1060px;margin:auto;padding:28px 34px 52px}.topbar{display:flex;justify-content:space-between;align-items:center;margin-bottom:70px}.brand{font:700 19px 'Space Grotesk',sans-serif;display:flex;align-items:center;gap:11px}.brand-mark{width:35px;height:35px;border-radius:11px;background:var(--ink);color:var(--sun);display:grid;place-items:center}.nav{display:flex;gap:20px;align-items:center}.nav a{font-size:13px;font-weight:700;text-decoration:none;color:var(--muted)}.nav a.active{color:var(--ink);border-bottom:2px solid #d8ad25;padding-bottom:5px}.layout{display:grid;grid-template-columns:1fr 440px;align-items:center;gap:60px}.eyebrow{font-weight:700;text-transform:uppercase;letter-spacing:2px;font-size:11px;color:#78631d}.intro h1{font:700 clamp(40px,5.5vw,64px)/1.02 'Space Grotesk',sans-serif;letter-spacing:-2.5px;margin:14px 0}.intro p{color:var(--muted);font-size:16px;line-height:1.7;max-width:490px}.card{background:var(--white);border:1px solid var(--line);border-radius:20px;padding:28px;box-shadow:0 8px 26px #4c3d0910}.card h2{font:700 24px 'Space Grotesk',sans-serif;letter-spacing:-.7px;margin:0}.card-head{margin-bottom:20px}.card-head p{font-size:13px;color:var(--muted);margin:6px 0 0}.tabs{display:flex;padding:4px;background:#f3f0e6;border-radius:10px;margin-bottom:19px}.tab{border:0;background:transparent;padding:10px 12px;flex:1;border-radius:8px;color:var(--muted);font:700 13px 'DM Sans',sans-serif;cursor:pointer}.tab.active{background:var(--ink);color:white}.form{display:grid;gap:14px}.field{display:grid;gap:7px}.field label{font-size:12px;font-weight:700}.field input,.field select{width:100%;border:1px solid var(--line);border-radius:9px;background:#fffefa;padding:12px 13px;font:14px 'DM Sans',sans-serif;color:var(--ink);outline:none}.field input:focus,.field select:focus{border-color:#b28d1a;box-shadow:0 0 0 3px #ffedb2}.field input::placeholder{color:#a5a195}.btn{border:0;border-radius:9px;background:var(--ink);color:#fff;padding:13px 17px;font:700 13px 'DM Sans',sans-serif;cursor:pointer}.btn:hover{background:var(--green)}.btn .arrow{float:right;color:var(--sun);font-size:16px;line-height:12px}.hidden{display:none!important}.checkline{display:flex;align-items:flex-start;gap:9px;font-size:12px;line-height:1.5;color:var(--muted)}.checkline input{accent-color:#222;margin-top:2px}.notice{font-size:11px;color:var(--muted);text-align:center;margin:0}.message{border-radius:8px;padding:10px 12px;background:#edf4e8;color:#314b30;font-size:12px;font-weight:600}.message.error{background:#fff0e8;color:#823a20}.footer{display:flex;justify-content:space-between;color:var(--muted);font-size:11px;margin-top:55px}@media(max-width:800px){.layout{grid-template-columns:1fr;gap:28px}.shell{padding:22px 20px 38px}.topbar{margin-bottom:44px}.intro h1{font-size:48px}.footer{margin-top:28px}}@media(max-width:460px){.card{padding:21px}.topbar{align-items:flex-start;gap:14px}.nav{gap:12px}.nav a{font-size:12px}}
  </style>
</head>
<body>
<main class="shell">
  <header class="topbar">
    <div class="brand"><span class="brand-mark">J</span> Java Learning Portal</div>
    <nav class="nav" aria-label="Main navigation"><a class="active" href="index.jsp">Login</a><a href="feedback.jsp">Course feedback</a></nav>
  </header>
  <section class="layout">
    <div class="intro"><div class="eyebrow">Student workspace · J2EE</div><h1>Learn the web.<br>Build what’s next.</h1><p>Sign in to your student space, or create an account to join your class and start learning.</p></div>
    <article class="card">
      <div class="card-head"><h2 id="account-title"><%= "signup".equals(formMode) ? "Create your account" : "Welcome back" %></h2><p id="account-subtitle"><%= "signup".equals(formMode) ? "Join your class and start learning." : "Sign in to continue your learning." %></p></div>
      <div class="tabs" role="tablist" aria-label="Account type"><button class="tab <%= "login".equals(formMode) ? "active" : "" %>" type="button" data-mode="login" role="tab" aria-selected="<%= "login".equals(formMode) %>">Log in</button><button class="tab <%= "signup".equals(formMode) ? "active" : "" %>" type="button" data-mode="signup" role="tab" aria-selected="<%= "signup".equals(formMode) %>">Sign up</button></div>
      <form class="form" id="account-form" method="post" action="index.jsp">
        <div class="field signup-only <%= "signup".equals(formMode) ? "" : "hidden" %>"><label for="student-name">Full name</label><input id="student-name" name="name" autocomplete="name" placeholder="Your full name" <%= "signup".equals(formMode) ? "required" : "" %>></div>
        <div class="field"><label for="rollno">Roll number</label><input id="rollno" name="rollno" autocomplete="username" placeholder="Enter your roll number" value="<%= escapeHtml(savedRoll) %>" required></div>
        <div class="field signup-only <%= "signup".equals(formMode) ? "" : "hidden" %>"><label for="course">Course</label><select id="course" name="course" <%= "signup".equals(formMode) ? "required" : "" %>><option value="" disabled selected>Select your course</option><option>MCA</option><option>BCA</option><option>MBA</option><option>BBA</option><option>M.Com</option><option>B.Com</option><option>M.Sc</option><option>B.Sc</option><option>M.Tech</option><option>B.Tech</option></select></div>
        <div class="field"><label for="password">Password</label><input id="password" name="password" type="password" autocomplete="current-password" placeholder="Enter your password" required minlength="6"></div>
        <label class="checkline signup-only <%= "signup".equals(formMode) ? "" : "hidden" %>"><input type="checkbox" name="agree" value="yes" <%= "signup".equals(formMode) ? "required" : "" %>><span>I agree to use this student portal for my course activities.</span></label>
        <% if (message.length() > 0) { %><div class="message <%= "error".equals(messageType) ? "error" : "" %>" role="status"><%= escapeHtml(message) %></div><% } %>
        <button class="btn" type="submit"><span id="account-action"><%= "signup".equals(formMode) ? "Create account" : "Log in" %></span><span class="arrow">↗</span></button>
        <p class="notice">Demo storage: accounts are kept in server memory and cleared when the app restarts.</p>
      </form>
    </article>
  </section>
  <footer class="footer"><span>Student Portal · J2EE Web Technologies</span><span>Learn · Practice · Grow</span></footer>
</main>
<script>
const tabs=[...document.querySelectorAll('.tab')];
tabs.forEach(tab=>tab.addEventListener('click',()=>{
  const signup=tab.dataset.mode==='signup';
  document.querySelectorAll('.tab').forEach(item=>{const active=item===tab;item.classList.toggle('active',active);item.setAttribute('aria-selected',active)});
  document.querySelectorAll('.signup-only').forEach(item=>{item.classList.toggle('hidden',!signup);const control=item.querySelector('input,select');if(control)control.required=signup});
  document.getElementById('account-title').textContent=signup?'Create your account':'Welcome back';
  document.getElementById('account-subtitle').textContent=signup?'Join your class and start learning.':'Sign in to continue your learning.';
  document.getElementById('account-action').textContent=signup?'Create account':'Log in';
  document.querySelector('input[name="password"]').autocomplete=signup?'new-password':'current-password';
}));
document.getElementById('account-form').addEventListener('submit',event=>{
  const signup=document.querySelector('.tab.active').dataset.mode==='signup';
  event.currentTarget.action='index.jsp?action='+(signup?'signup':'login');
});
</script>
</body>
</html>

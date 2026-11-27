<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*,java.util.concurrent.CopyOnWriteArrayList,java.text.SimpleDateFormat,java.security.MessageDigest" %>
<%!
  private static String escapeFeedback(String value) {
    if (value == null) return "";
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
  }
  @SuppressWarnings("unchecked")
  private static List<Map<String, String>> feedbackStore(javax.servlet.ServletContext app) {
    synchronized (app) {
      List<Map<String, String>> records = (List<Map<String, String>>) app.getAttribute("studentFeedback");
      if (records == null) {
        records = new CopyOnWriteArrayList<Map<String, String>>();
        app.setAttribute("studentFeedback", records);
      }
      return records;
    }
  }
  private static boolean validChoice(String value) {
    return "Strongly agree".equals(value) || "Agree".equals(value) || "Neutral".equals(value) || "Disagree".equals(value) || "Strongly disagree".equals(value);
  }
%>
<%
  request.setCharacterEncoding("UTF-8");
  String roll = (String) session.getAttribute("studentRoll");
  if (roll == null) {
    response.sendRedirect("index.jsp");
    return;
  }

  String message = "";
  boolean showRecordedPopup = Boolean.TRUE.equals(session.getAttribute("feedbackRecorded"));
  session.removeAttribute("feedbackRecorded");

  String csrfToken = (String) session.getAttribute("feedbackCsrf");
  if (csrfToken == null) {
    csrfToken = UUID.randomUUID().toString();
    session.setAttribute("feedbackCsrf", csrfToken);
  }

  Map<String, Map<String, String>> accounts = (Map<String, Map<String, String>>) application.getAttribute("studentAccounts");
  Map<String, String> student = accounts == null ? null : accounts.get(roll);
  String studentName = student == null ? "Student" : student.get("name");

  if ("POST".equalsIgnoreCase(request.getMethod())) {
    String submittedToken = request.getParameter("csrfToken");
    if (submittedToken == null || !MessageDigest.isEqual(csrfToken.getBytes("UTF-8"), submittedToken.getBytes("UTF-8"))) {
      message = "Your form expired. Please reload the page and try again.";
    } else {
      String[] answers = new String[5];
      boolean complete = true;
      for (int i = 0; i < answers.length; i++) {
        answers[i] = request.getParameter("q" + (i + 1));
        if (!validChoice(answers[i])) complete = false;
      }
      if (!complete) {
        message = "Please select one response for each of the five questions.";
      } else {
        Map<String, String> record = new LinkedHashMap<String, String>();
        record.put("rollno", roll);
        record.put("name", studentName);
        for (int i = 0; i < answers.length; i++) record.put("q" + (i + 1), answers[i]);
        String problems = request.getParameter("problems");
        record.put("problems", problems == null ? "" : problems.trim());
        record.put("submittedAt", new SimpleDateFormat("yyyy-MM-dd HH:mm:ss Z").format(new Date()));
        feedbackStore(application).add(record);
        session.setAttribute("feedbackRecorded", Boolean.TRUE);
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
  <title>Course Feedback — Student Portal</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@500;600;700&display=swap" rel="stylesheet">
  <style>
    :root{--paper:#fff9df;--sun:#ffe889;--ink:#171714;--muted:#68675e;--line:#ded9c5;--white:#fffef9;--green:#334f36}*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font-family:'DM Sans',sans-serif;min-height:100vh}.shell{max-width:900px;margin:auto;padding:28px 34px 50px}.topbar{display:flex;justify-content:space-between;align-items:center;margin-bottom:55px}.brand{font:700 19px 'Space Grotesk',sans-serif;display:flex;align-items:center;gap:11px}.brand-mark{width:35px;height:35px;border-radius:11px;background:var(--ink);color:var(--sun);display:grid;place-items:center}.nav{display:flex;gap:20px}.nav a{font-size:13px;font-weight:700;text-decoration:none;color:var(--muted)}.nav a.active{color:var(--ink);border-bottom:2px solid #d8ad25;padding-bottom:5px}.intro{margin-bottom:25px}.eyebrow{font-weight:700;text-transform:uppercase;letter-spacing:2px;font-size:11px;color:#78631d}.intro h1{font:700 clamp(36px,5vw,52px)/1.04 'Space Grotesk',sans-serif;letter-spacing:-2px;margin:12px 0 9px}.intro p{margin:0;color:var(--muted);font-size:15px;line-height:1.6}.student{margin-top:12px;font-size:13px;color:var(--muted)}.card{background:var(--white);border:1px solid var(--line);border-radius:20px;padding:28px;box-shadow:0 8px 26px #4c3d0910}.form{display:grid;gap:19px}.question{margin:0;padding:0;border:0;border-top:1px solid #eee9d9;padding-top:17px}.question legend{font-size:14px;font-weight:700;line-height:1.5;padding:0;margin-bottom:12px}.choices{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:8px}.choice{cursor:pointer;position:relative}.choice input{position:absolute;opacity:0;inset:0;width:100%;height:100%;cursor:pointer}.choice span{height:100%;min-height:53px;padding:8px 5px;border:1px solid var(--line);border-radius:9px;display:flex;align-items:center;justify-content:center;gap:6px;text-align:center;font-size:11px;font-weight:600;color:var(--muted);line-height:1.3;transition:.15s}.choice span:before{content:'○';font-size:14px;color:#aaa493}.choice input:checked+span{background:#fff2c5;border-color:#d5b139;color:var(--ink)}.choice input:checked+span:before{content:'✓';font-weight:700;color:#263e28}.choice input:focus-visible+span{outline:3px solid #d7b849;outline-offset:2px}.field{display:grid;gap:7px}.field>label{font-size:12px;font-weight:700}.field textarea{width:100%;border:1px solid var(--line);border-radius:9px;background:#fffefa;padding:12px 13px;font:14px 'DM Sans',sans-serif;color:var(--ink);outline:none;min-height:130px;resize:vertical;line-height:1.55}.field textarea:focus{border-color:#b28d1a;box-shadow:0 0 0 3px #ffedb2}.hint{font-size:11px;color:var(--muted)}.btn{border:0;border-radius:9px;background:var(--ink);color:white;padding:14px 18px;font:700 13px 'DM Sans',sans-serif;cursor:pointer}.btn:hover{background:var(--green)}.btn span{float:right;color:var(--sun);font-size:16px;line-height:12px}.message{border-radius:8px;padding:11px 13px;background:#fff0e8;color:#823a20;font-size:13px;font-weight:600}.footer{display:flex;justify-content:space-between;color:var(--muted);font-size:11px;margin-top:24px}@media(max-width:650px){.shell{padding:22px 17px 36px}.topbar{margin-bottom:38px}.card{padding:20px}.choices{grid-template-columns:repeat(2,minmax(0,1fr))}.choice:last-child{grid-column:span 2}.question legend{font-size:13px}.choice span{min-height:44px}.nav{gap:12px}.nav a{font-size:12px}}@media(max-width:380px){.topbar{align-items:flex-start;gap:12px}.brand{font-size:16px}.nav{gap:8px}.choices{grid-template-columns:1fr 1fr}.choice span{font-size:10px}}
  </style>
</head>
<body>
<main class="shell">
  <header class="topbar">
    <div class="brand"><span class="brand-mark">J</span> Java Learning Portal</div>
    <nav class="nav" aria-label="Main navigation"><a href="index.jsp">Login</a><a class="active" href="feedback.jsp">Course feedback</a><a href="index.jsp?action=logout">Log out</a></nav>
  </header>
  <section class="intro">
    <div class="eyebrow">Student voice · Campus experience</div>
    <h1>Share your experience.</h1>
    <p>Please answer these five questions about your campus environment, behavior, and teachers. Your feedback helps us understand what students are experiencing.</p>
    <div class="student">Signed in as <strong><%= escapeFeedback(studentName) %></strong></div>
  </section>
  <section class="card">
    <form class="form" method="post" action="feedback.jsp" id="feedback-form">
      <input type="hidden" name="csrfToken" value="<%= escapeFeedback(csrfToken) %>">
      <fieldset class="question"><legend>1. The campus is clean, safe, and comfortable for learning.</legend><div class="choices"><label class="choice"><input type="radio" name="q1" value="Strongly agree" required><span>Strongly agree</span></label><label class="choice"><input type="radio" name="q1" value="Agree"><span>Agree</span></label><label class="choice"><input type="radio" name="q1" value="Neutral"><span>Neutral</span></label><label class="choice"><input type="radio" name="q1" value="Disagree"><span>Disagree</span></label><label class="choice"><input type="radio" name="q1" value="Strongly disagree"><span>Strongly disagree</span></label></div></fieldset>
      <fieldset class="question"><legend>2. Students and staff treat one another with respect on campus.</legend><div class="choices"><label class="choice"><input type="radio" name="q2" value="Strongly agree" required><span>Strongly agree</span></label><label class="choice"><input type="radio" name="q2" value="Agree"><span>Agree</span></label><label class="choice"><input type="radio" name="q2" value="Neutral"><span>Neutral</span></label><label class="choice"><input type="radio" name="q2" value="Disagree"><span>Disagree</span></label><label class="choice"><input type="radio" name="q2" value="Strongly disagree"><span>Strongly disagree</span></label></div></fieldset>
      <fieldset class="question"><legend>3. I feel comfortable asking teachers for help when I need it.</legend><div class="choices"><label class="choice"><input type="radio" name="q3" value="Strongly agree" required><span>Strongly agree</span></label><label class="choice"><input type="radio" name="q3" value="Agree"><span>Agree</span></label><label class="choice"><input type="radio" name="q3" value="Neutral"><span>Neutral</span></label><label class="choice"><input type="radio" name="q3" value="Disagree"><span>Disagree</span></label><label class="choice"><input type="radio" name="q3" value="Strongly disagree"><span>Strongly disagree</span></label></div></fieldset>
      <fieldset class="question"><legend>4. Teachers explain lessons clearly and make time for student questions.</legend><div class="choices"><label class="choice"><input type="radio" name="q4" value="Strongly agree" required><span>Strongly agree</span></label><label class="choice"><input type="radio" name="q4" value="Agree"><span>Agree</span></label><label class="choice"><input type="radio" name="q4" value="Neutral"><span>Neutral</span></label><label class="choice"><input type="radio" name="q4" value="Disagree"><span>Disagree</span></label><label class="choice"><input type="radio" name="q4" value="Strongly disagree"><span>Strongly disagree</span></label></div></fieldset>
      <fieldset class="question"><legend>5. Teachers treat students fairly and encourage them to do their best.</legend><div class="choices"><label class="choice"><input type="radio" name="q5" value="Strongly agree" required><span>Strongly agree</span></label><label class="choice"><input type="radio" name="q5" value="Agree"><span>Agree</span></label><label class="choice"><input type="radio" name="q5" value="Neutral"><span>Neutral</span></label><label class="choice"><input type="radio" name="q5" value="Disagree"><span>Disagree</span></label><label class="choice"><input type="radio" name="q5" value="Strongly disagree"><span>Strongly disagree</span></label></div></fieldset>
      <div class="field"><label for="problems">Would you like to tell us about any problems or concerns?</label><textarea id="problems" name="problems" placeholder="Describe any problems you have experienced or support you would like…"></textarea><span class="hint">Please avoid including passwords or other sensitive personal information.</span></div>
      <% if (message.length() > 0) { %><div class="message" role="alert"><%= escapeFeedback(message) %></div><% } %>
      <button class="btn" type="submit">Submit feedback <span>↗</span></button>
    </form>
  </section>
  <footer class="footer"><span>Student Portal · J2EE Web Technologies</span><span>Demo feedback is held in server memory until the app restarts.</span></footer>
</main>
<% if (showRecordedPopup) { %><script>alert('Your response is recorded.');</script><% } %>
</body>
</html>

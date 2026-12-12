// ================= Artizan - external java script =================

// ---------- Dynamic Picture & Text ----------
// clicking the banner changes the picture and the text depending on the time
function changeLoginBanner() {
  var now = new Date();
  var hour = now.getHours();
  var message;

  // it's morning
  if (hour < 12)
    message = "Good Morning";

  if (hour >= 12) {
    // before 6 PM
    if (hour < 18)
      message = "Good Afternoon";

    // after 6 PM
    if (hour >= 18)
      message = "Good Evening";
  } // end if

  document.getElementById("top").style.backgroundImage = "url(images/workshop.jpg)";
  document.getElementById("bannerTitle").innerHTML = message;
  document.getElementById("bannerLine").innerHTML = "Welcome to Artizan!";
}

// ---------- Form Validation (before the form goes to the server) ----------
function validateLogin() {
  if (typeof Page_ClientValidate == "function" && !Page_ClientValidate())
    return false;

  var email = document.getElementById("txtEmail").value;
  if (email == "") {
    window.alert("Email must be filled out");
    return false;
  }

  var password = document.getElementById("txtPassword").value;
  if (password == "") {
    window.alert("Password must be filled out");
    return false;
  }
  return true;
}

function validateSignup() {
  // first run the ASP.NET validators (they show the red messages next to the fields)
  if (typeof Page_ClientValidate == "function" && !Page_ClientValidate())
    return false;

  var password = document.getElementById("txtPassword").value;
  var password2 = document.getElementById("txtPassword2").value;
  var terms = document.getElementById("chkTerms");

  if (password == "") {
    window.alert("Password must be filled out");
    return false;
  }

  if (password.length < 6) {
    window.alert("Password must be at least 6 characters");
    return false;
  }

  if (password != password2) {
    window.alert("Passwords do not match");
    return false;
  }

  if (terms != null && !terms.checked) {
    window.alert("You must agree to the terms");
    return false;
  }
  return true;
}

// used by the CustomValidator of the terms check box (Signup.aspx)
function checkTerms(source, args) {
  args.IsValid = document.getElementById("chkTerms").checked;
}

// shows how strong the password is while the user is typing (keyup event)
function passwordStrength() {
  var password = document.getElementById("txtPassword").value;
  var text = document.getElementById("strength");
  var score = 0;

  if (password.length >= 6) score++;
  if (password.length >= 10) score++;
  if (/[0-9]/.test(password)) score++;
  if (/[A-Z]/.test(password)) score++;
  if (/[^A-Za-z0-9]/.test(password)) score++;

  if (password == "") {
    text.innerHTML = "";
  } else if (score <= 2) {
    text.innerHTML = "Weak password";
    text.style.color = "red";
  } else if (score <= 3) {
    text.innerHTML = "Medium password";
    text.style.color = "orange";
  } else {
    text.innerHTML = "Strong password";
    text.style.color = "green";
  }
}

// ---------- Functions and Events ----------
// make the product photo bigger when the mouse is over it
function zoomIn(img) {
  img.style.transform = "scale(1.08)";
}

function zoomOut(img) {
  img.style.transform = "scale(1)";
}

// show the photo the seller chose before uploading it
function previewPhoto(input) {
  if (input.files && input.files[0]) {
    var reader = new FileReader();
    reader.onload = function (e) {
      document.getElementById("photoPreview").src = e.target.result;
    };
    reader.readAsDataURL(input.files[0]);
  }
}

function showChosenPhoto(list) {
  document.getElementById("photoPreview").src = list.value;
}

// ---------- Dynamic Elements ----------
// when the page is loaded we create a "back to top" button with JavaScript
window.onload = function () {
  var button = document.createElement("a");
  button.href = "#pageTop";
  button.innerHTML = "&#8593;";
  button.className = "to-top";
  button.title = "Back to top";
  document.body.appendChild(button);

  // show it only after the user scrolls down
  window.onscroll = function () {
    if (document.documentElement.scrollTop > 300)
      button.style.display = "block";
    else
      button.style.display = "none";
  };
};

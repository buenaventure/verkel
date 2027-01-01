import select2 from 'select2'

// select2's CommonJS build exports a factory that registers the jQuery plugin.
select2(window, $)

document.addEventListener("turbo:load", function () {
  $('.select2').select2({
    theme: 'bootstrap-5',
  });
})

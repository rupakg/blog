// The menu and search popovers belong to the narrow layout. Close them when the
// window crosses into another layout, or they stay floating over the wide one.
(function () {
  ['(min-width: 62em)', '(min-width: 72em)'].forEach(function (query) {
    var media = window.matchMedia(query);
    var close = function () {
      document.querySelectorAll('.topbar [popover]').forEach(function (el) {
        if (el.hidePopover) el.hidePopover();
      });
    };
    if (media.addEventListener) media.addEventListener('change', close);
  });
})();

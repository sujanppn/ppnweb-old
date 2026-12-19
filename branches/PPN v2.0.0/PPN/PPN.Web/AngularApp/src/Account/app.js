

(function () {
    var dependencies =
        [
            'ngRoute',
            'blockUI',
            'angularFileUpload',
            'CommonModule',
            'ngSanitize',
            'inform',
            'showdown',
            'ngAnimate',
            'vcRecaptcha'
        ];

    var app = angular.module('AccountModule', dependencies);

    var baseUrl = $("base").first().attr("href");
    app.constant('baseUrl', baseUrl);

    app.run(['$http', '$rootScope', '$location', function ($http, $rootScope, $location) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;

        $rootScope.$on('$routeChangeStart', function (event, next) {
           
        });
    }]);

})();
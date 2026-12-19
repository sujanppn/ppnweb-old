(function () {
    var module = angular.module('ParentRequestLand', []);
    var baseUrl = $("base").first().attr("href");
    module.constant('baseUrl', baseUrl);
    getQueryStringValue = function (key) {
        return unescape(window.location.search.replace(new RegExp("^(?:.*[&\\?]" + escape(key).replace(/[\.\+\*]/g, "\\$&") + "(?:\\=([^&]*))?)?.*$", "i"), "$1"));
    };
    module.controller('ParentRequestLandCtrl', ['$scope', '$http', '$timeout', '$location',
        function ($scope, $http, $timeout, $location) {
            var guid = getQueryStringValue('guid');
            var email = getQueryStringValue('email');
            $scope._viewModel = {};
            var getAcceptStatus = function () {
                $http.get(apiURL + '/Parent/PlayerParentMapAccept/' + guid).then(function (data) {
                    if (data && data.data && data.data.Data == "accepted") {
                        $timeout(function () {
                            location.assign(baseURL + '/account/#/parentregister?guid=' + guid + '&email=' + email);
                        }, 1000);
                    }
                    if (data && data.data && data.data.Data == "joined") {
                        $timeout(function () {
                            location.assign(baseURL + '/account/#/login');
                        }, 1000);
                    }
                }, function (r, s) {
                    $('#displayTextId').text("");
                    $('#displayTextId').text("Request is not valied.");
                    $timeout(function () {
                        location.assign(baseURL);
                    }, 2000);
                });
            };
            if (guid) {
                getAcceptStatus();
            }
        }]);
})();

(function (module) {

    module.controller('PlayerTickerCtrl', ['$scope', 'API', function ($scope, API) {
        var timezoneOffset = new Date().getTimezoneOffset() * (-1);
        var GetTickerNotificationList = function () {

            API.get('/Organization/ShowValidTicker/' + timezoneOffset.toString() + '/' + 0, false).then(function (data) {
                $scope.TickerNotificationList = data;
            });
        };
        GetTickerNotificationList();

    }]);

})(angular.module('PlayerModuleSPA'));
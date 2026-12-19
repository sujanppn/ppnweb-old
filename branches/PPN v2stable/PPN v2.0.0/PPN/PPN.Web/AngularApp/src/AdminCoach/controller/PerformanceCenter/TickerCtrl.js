

(function (module) {

    module.controller('TickerCtrl', ['$scope', 'API', function ($scope, API) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
            //$scope.isOrgValid = true;
        }


        var GetTickerNotificationList = function () {
            //  alert('CoachTickerCtrl');

            API.get('/Organization/ShowValidTicker/' + global.userTimezoneOffset + '/' + _orgId, false).then(function (data) {
                $scope.TickerNotificationList = data;
            });
        };
        GetTickerNotificationList();

    }]);


})(angular.module('AdminCoachModuleSPA'));
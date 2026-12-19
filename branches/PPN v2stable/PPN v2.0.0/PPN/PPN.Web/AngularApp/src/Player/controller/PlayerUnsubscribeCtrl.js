
(function (module) {


    module.controller('PlayerUnsubscribeCtrl', ['$scope', '$http', 'blockUI', '$timeout', '$location', 'API', '$window', function ($scope, $http, blockUI, $timeout, $location, API, $window) {

        $scope.IsShow = false;
        $window.document.title = "Unsubscribe";
        $scope.ppnLogo = baseURL + "/Content/assets/images/ppn/logo-invert.png";

        var GetCurrentUserOrgSubscription = function () {
            API.get('/Notification/GetCurrentUserOrgSubscriptions', false).then(function (data) {

                $scope.LstOfOrg = data.Data;

            });
        }; GetCurrentUserOrgSubscription();

        var unsubscribeFromOrg = function (orgId, organizationName) {

            API.get('/Notification/UnsubscribeOrgEmailNotification/' + orgId).then(function (result) {

                console.log(result);

                $scope.UnsubscribeMsg = "You are successfully unsubscribed from  " + organizationName + ' !';
                $scope.IsShow = true;
                GetCurrentUserOrgSubscription();

            }, function (r, s) {
                console.log(r);

            });

        };


        $scope.getOrgDetails = function (item) {

            if (item.IsUnsubscribed === false) {


                if (item.OrganizationId === null || typeof item.OrganizationId == 'undefined' || item.OrganizationId == "") {
                    item.OrganizationId = 0;
                    unsubscribeFromOrg(item.OrganizationId, item.OrganizationName);
                } else {

                    unsubscribeFromOrg(item.OrganizationId, item.OrganizationName);
                }
            }
        };


        var subscribeAgain = function (orgId, organizationName) {

            API.get('/Notification/ReSubscribeOrgEmailNotification/' + orgId).then(function (result) {

                console.log(result);
                $scope.UnsubscribeMsg = "You are successfully subscribe in  " + organizationName + ' !';
                $scope.IsShow = true;
                GetCurrentUserOrgSubscription();

            }, function (r, s) {
                console.log(r);

            });

        };



        $scope.subscribeAgain = function (item) {
            $scope.IsShow = false;
            if (item.OrganizationId === null || typeof item.OrganizationId == 'undefined' || item.OrganizationId == "") {
                item.OrganizationId = 0;
                subscribeAgain(item.OrganizationId, item.OrganizationName);
            } else {

                subscribeAgain(item.OrganizationId, item.OrganizationName);
            }
        };


    }]);


})(angular.module('PlayerModuleSPA'));

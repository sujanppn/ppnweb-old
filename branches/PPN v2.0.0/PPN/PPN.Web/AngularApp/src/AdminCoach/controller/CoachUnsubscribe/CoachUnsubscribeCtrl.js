

(function (module) {


    module.controller('CoachUnsubscribeCtrl', ['$scope', '$http', 'blockUI', '$timeout', '$location', 'API', '$window',
        function ($scope, $http, blockUI, $timeout, $location, API, $window) {

            $window.document.title = "Unsubscribe";

            $scope.IsShow = false;
            $scope.ppnLogo = baseURL + "/Content/assets/images/ppn/logo-invert.png";

            var GetCurrentUserOrgSubscription = function () {
                API.get('/Notification/GetCurrentUserOrgSubscriptions').then(function (data) {

                    if (data && data['Data']) {
                        $scope.LstOfOrg = data['Data'];
                    }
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


})(angular.module('AdminCoachModuleSPA'));

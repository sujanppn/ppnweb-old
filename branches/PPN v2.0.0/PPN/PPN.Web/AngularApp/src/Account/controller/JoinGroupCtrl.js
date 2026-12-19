

(function (module) {

    module.controller("JoinGroupCtrl", ['$scope', '$http', '$timeout', 'API', '$location', 'blockUI',
        function ($scope, $http, $timeout, API, $location, blockUI) {

            var path = $location.search();

            var _joinGroupId = null;
            $scope.orgName = "";
            $scope._isLogin = false;
            localStorage._JoinToEventMetaId = "";
            var checkGroupCodeIsCorrectOrNot = function () {
                if (path && path.groupcode && path.groupcode != '0') {
                    API.get('/Teams/GetPublicGroup?code=' + path.groupcode).then(function (data) {
                        if (data && data.Data) {
                            _joinGroupId = data.Data.OrgGroupId;
                            $scope.orgName = data.Data.OrganizationName;
                            if (localStorage && localStorage['_Token']) {
                                $scope._isLogin = true;
                                //if login yes
                                // if already login
                                //call API to join group
                            } else {
                                //if login no
                                $scope._isLogin = false;
                                // var url = baseURL + '/account/#/login' + '?groupcode=' + path.groupcode + '&type=' + 'pl' + '&spId=' + path.spId + '&jGId=' + _joinGroupId;
                                // location.assign(url);
                                // return;
                            }
                        } else {
                            location.assign(baseURL + "/invalidRequest.html");
                        }
                    }, function (errorRes) {
                        location.assign(baseURL + "/invalidRequest.html");
                    });
                } else {
                    location.assign(baseURL + "/invalidRequest.html");
                }
            }; checkGroupCodeIsCorrectOrNot();
            var goToPerformanceCenter = function () {
                var url = baseURL + '/user-p#/playerhome/';
                location.assign(url);
            };
            $scope.goToPerformanceCenter = function () {
                goToPerformanceCenter();
            };
            $scope.JoinGroup = function () {
                var seasionId = 0;
                if (path && path.cSId) {
                    seasionId = path.cSId;
                }
                API.get('/Register/JoinGroupUsingGroupId/' + _joinGroupId + '/' + seasionId).then(function (data) {
                    goToPerformanceCenter();
                });
            };

            $scope._logInToJoinGroup = function () {

                var url = baseURL + '/account/#/login' + '?groupcode=' + path.groupcode + '&spId=' + path.spId + '&jGId=' + _joinGroupId;
                if (path.cSId && path.cSId > 0)
                    url += "&cSId=" + path.cSId;
                location.assign(url);
            };

            $scope._signUpToJoinGroup = function () {

                var url = baseURL + '/account/#/register' + '?groupcode=' + path.groupcode + '&spId=' + path.spId;
                if (path.cSId && path.cSId > 0)
                    url += "&cSId=" + path.cSId;
                location.assign(url);
            };

        }]);

})(angular.module('AccountModule'));
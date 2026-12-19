(function (module) {

    module.controller('OrgAccessTokenCtrl', ['$scope', 'API', '$rootScope', 'localStorageService',
        function ($scope, API, $rootScope, localStorageService) {

            var _orgId = localStorageService.getOrgId();
            $scope.orgAccessToken = null;
            $scope.newToken = null;

            $scope.getOrgAccessToken = function (e) {
                API.get('/organization/GetOrgAccessToken/' + _orgId).then(function (data) {
                    if (data.Data) {
                        $scope.orgAccessToken = data.Data;
                    }
                    else {
                        $scope.orgAccessToken = null;
                    }
                });
            }

            $scope.generateOrgAccessToken = function () {
                API.get('/organization/GetOrgAccessToken/' + _orgId + "/true").then(function (data) {
                    if (data.Data) {
                        $scope.newToken = data.Data;
                        global.slideModalShow('#OrgAccessTokenSlider', '.page-header', 'S');
                    }
                    else {
                        $scope.orgAccessToken = null;
                    }
                });
            }

            $scope.editOrgAccessToken = function (orgAccessToken) {
                $scope.newToken = null;
                $scope.newToken = angular.copy(orgAccessToken, $scope.newToken);
                global.slideModalShow('#OrgAccessTokenSlider', '.page-header', 'S');
            }
            
            $scope.saveOrgAccessToken = function () {
                var model = {
                    OrgAccessTokenId: $scope.newToken.OrgAccessTokenId,
                    TokenGUID: $scope.newToken.TokenGUID,
                    IpAddress: $scope.newToken.IpAddress,
                    DomainName: $scope.newToken.DomainName,
                    IsActive: $scope.newToken.IsActive,
                    OrganizationId: _orgId
                };
                API.post('/organization/UpdateOrgAccessToken', JSON.stringify(model)).then(function (data) {
                    if (model.IsActive === true) {
                        $scope.getOrgAccessToken();
                        global.slideModalShow('#OrgAccessTokenSlider', '.page-header', 'S');
                        $('#OrgAccessTokenSlider.popupSlide').attr('size', '');
                    }
                    else {
                        window.location.reload();
                    }
                });
            };

            $scope.deleteOrgAccessToken = function (orgAccessTokenId) {
                API.delete("/organization/DeleteOrgAccessToken/" + orgAccessTokenId).then(function (data) {
                    $scope.orgAccessToken = null;
                });
            }

        }]);

})(angular.module('AdminCoachModuleSPA'));
(function (module) {

    module.controller('RedirectPageCtrl', ['$scope', 'API', 'blockUI', '$timeout', '$window', '$location', '$rootScope',
        function ($scope, API, blockUI, $timeout, $window, $location, $rootScope) {

        $scope.goToOrganizationSetup = function () {
            window.location = baseURL + '/admin-c#/organization?orgid=0';
        };

        $scope.goToPerformanceCenter = function () {
            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];

            if (roleList && roleList.length > 0) {
                localStorage['_OrgId'] = roleList[0].OrganizationId;               
            }
            
            window.location = baseURL + '/admin-c#/home';
        };
        
    }]);

})(angular.module('RedirectPageModule', []));
(function (module) {
    module.controller('ParentLandPageCtrl', ['$scope', 'API', '$rootScope', 'PlayerParent', 'dialogService', '$location', function ($scope, API, $rootScope, PlayerParent, dialogService, $location) {
        var userTimezone = new Date().getTimezoneOffset() * (-1);

        $scope.goForAddChild = function () {
            $location.url('/playerparentmap?addslider=true');
        };

        


    }]);
})(angular.module('PlayerModuleSPA'));



(function (module) {

    module.controller('OrgSmtpMailCtrl', ['$scope', 'API', '$location', function ($scope, API, $location) {

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        $scope._orgSmtpListModel = {
            SmtpMailList:[],
        };

        $scope._orgSmtpModel = {
            DisplayName: '',
            Email: '',
            Host: '',
            Port: '',
            Username: '',
            Password:'',
        };

        $scope.addOrgSmtpMail = function () {

            $scope.Heading = "Add SMPT Details";            
            global.slideModalShow('#AddEditOrgSmtpMailSlider', '.page-header', 'S');
            

        };

        $scope.saveOrgSmtpMail = function () {

            //API.post('/organization/saveOrgSmtp', JSON.stringify($scope._orgSmtpModel)).then(function (data) {
            //    $scope._orgSmtpModel = {};
            //});

        };

        $scope.editSmtpMail = function () {

            $scope.Heading = "Update SMPT Details";
            global.slideModalShow('#AddEditOrgSmtpMailSlider', '.page-header', 'S');
        
        };


        $scope.deleteSmtpMail = function () {

        };


        $scope.AddEditOrgSmtpMailSliderCloseBtn = function () {
            global.slideModalShow('#AddEditOrgSmtpMailSlider', '.page-header', 'S');
            $('#AddEditOrgSmtpMailSlider.popupSlide').removeAttr('size');
        };
        $scope.AddEditOrgSmtpMailSliderCompExp = function () {
            global.slideModalMinMax('#AddEditOrgSmtpMailSlider', '.page-header', 'S');
        };


    }]);

})(angular.module('AdminCoachModuleSPA'));
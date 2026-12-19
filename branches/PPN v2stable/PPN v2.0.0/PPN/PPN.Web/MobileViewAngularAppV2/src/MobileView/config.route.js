

(function (app) {

    var mv = '?v=2019.02.25.12.40';

    app.config(['$routeProvider', function ($routeProvider) {
        $routeProvider.
            //when('/eventdetail/:eventMetaId', {
            //    templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvActivityEntry.html' + mv
            //}).
            when('/eventdetail/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvEventDetail.html' + mv,
                //resolve: resolver(true)
            }).
            when('/event/signup/:eventMetaId/:autoSingVal/:willPayByCash/:multipleEvents/:attendeesTotalFee', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvEventPayment.html' + mv
            }).
            when('/payment/success/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvEventPaymentSuccess.html' + mv
            }).
            when('/billing/address/:eventMetaId/:autoSingVal/:billingAddressLenght/:willPayByCash/:multipleEvents/:attendeesTotalFee', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvBillingAddress.html' + mv
            }).
            when('/program/execute/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvProgramExecute.html' + mv
            }).
            //when('/program/executecoach/:eventMetaId/:pbTemplateId', {
            //    templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvProgramExecuteCoach.html' + mv
            //}).
            when('/program/executecoach/:eventMetaId/:pbTemplateId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvProgramExecuteCoachV2.html' + mv
            }).
            when('/program/mvdummy/coach/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvDummy.html' + mv
            }).
            when('/report/injury/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvInjuryReport.html' + mv
            }).
            when('/report/survey/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvSurveyReport.html' + mv
            }).
            when('/report/evaluation/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvEvaluationReport.html' + mv
                // templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvPlayerEvaluationReport.html' + mv
            }).
            when('/report/demo/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/Demo.html' + mv
            }).
            when('/activity/entry/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvActivityEntry.html' + mv
            }).
            when('/playeractivitylog/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/PlayerActivityLog/MvPlayerActivityLog.html' + mv
            }).
            when('/report/playerevaluation/', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvPlayerEvaluationReport/MvPlayerEvaluationReport.html' + mv
            }).
            when('/survey/takesurvey/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvTakeSurvey/MvTakeSurveyPage.html' + mv
            }).
            when('/survey/selectbodypart/:eventMetaId', {
                templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/MvTakeSurvey/bodyPartImageView.html' + mv
            }).
            otherwise({
                redirectTo: '/eventdetail'
            });
    }]);

    var resolver = function (value) {

        return {
            load: ['$q', '$location', '$rootScope', function ($q, $location, $rootScope) {

                var deferred = $q.defer();

                deferred.resolve();

                $("#loadingDivEvtDetail").show();

                return deferred.promise;
            }]
        };
    };


})(angular.module('MobileViewModule'));
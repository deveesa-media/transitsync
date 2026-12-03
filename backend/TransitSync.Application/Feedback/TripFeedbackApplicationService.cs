namespace TransitSync.Application.Feedback;

public sealed class TripFeedbackApplicationService(ITripFeedbackService feedbackService)
    : ITripFeedbackApplicationService
{
    private static readonly HashSet<string> DriverFeedbackValues = ["good", "no", "notApplicable"];
    private static readonly HashSet<string> IssueValues =
        ["crowded", "recklessDriver", "airConditioning", "darkStation", "newRoute"];

    public Task<FeedbackSubmitResult> SubmitAsync(
        SubmitTripFeedbackCommand command,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(command);
        if (string.IsNullOrWhiteSpace(command.TripId) || command.TripId.Length > 200)
        {
            return Task.FromResult(FeedbackSubmitResult.InvalidTripId);
        }

        if (!DriverFeedbackValues.Contains(command.DriverFeedback) || !IssueValues.Contains(command.Issue))
        {
            return Task.FromResult(FeedbackSubmitResult.InvalidFeedbackType);
        }

        return feedbackService.SubmitAsync(command, cancellationToken);
    }
}

public interface ITripFeedbackApplicationService
{
    Task<FeedbackSubmitResult> SubmitAsync(
        SubmitTripFeedbackCommand command,
        CancellationToken cancellationToken = default);
}

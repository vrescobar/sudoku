from django.http import HttpResponse


def privacy(request):
    return HttpResponse("The Handwritten Sudoku does use, record, transmit, or copy an personal or device information of any kind on any media, record or system.")
